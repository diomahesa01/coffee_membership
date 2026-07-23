import 'dart:async';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;

enum ImageFormat { png, jpeg, heic }

class ProcessedImage {
  final Uint8List bytes;
  final ImageFormat format;

  const ProcessedImage({required this.bytes, required this.format});
}

class MenuService {
  static const int _maxFileSize = 1048576;
  static const double _pickerMaxDimension = 800;
  static const int _pickerQuality = 80;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Stream<QuerySnapshot> getMenus() {
    return _firestore.collection('menus').orderBy('nama').snapshots();
  }

  Future<XFile?> pickGambar() async {
    return await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: _pickerMaxDimension,
      maxHeight: _pickerMaxDimension,
      imageQuality: _pickerQuality,
    );
  }

  ImageFormat _detectFormat(Uint8List bytes) {
    if (bytes.length < 12) return ImageFormat.jpeg;

    if (bytes[0] == 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E && bytes[3] == 0x47) {
      return ImageFormat.png;
    }

    if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) {
      return ImageFormat.jpeg;
    }

    if (bytes[4] == 0x66 && bytes[5] == 0x74 && bytes[6] == 0x79 && bytes[7] == 0x70) {
      const heicBrands = ['heic', 'heix', 'heim', 'heis', 'mif1', 'msf1'];
      for (int i = 8; i + 4 <= bytes.length && i < 32; i += 4) {
        final brand = String.fromCharCodes(bytes.sublist(i, i + 4));
        if (heicBrands.contains(brand)) return ImageFormat.heic;
      }
    }

    throw FirebaseException(
      plugin: 'storage',
      code: 'invalid-format',
      message: 'Format gambar tidak didukung.',
    );
  }

  Future<ProcessedImage> prepareGambar(XFile xfile) async {
    final bytes = await xfile.readAsBytes();

    final format = _detectFormat(bytes);

    if (bytes.length <= _maxFileSize) {
      return ProcessedImage(bytes: bytes, format: format);
    }

    if (format == ImageFormat.heic) {
      throw FirebaseException(
        plugin: 'storage',
        code: 'too-large',
        message: 'Ukuran gambar HEIC terlalu besar.',
      );
    }

    final optimized = await _iterativeCompress(bytes);

    if (optimized.length > _maxFileSize) {
      throw FirebaseException(
        plugin: 'storage',
        code: 'too-large',
        message: 'Ukuran gambar masih terlalu besar.',
      );
    }

    return ProcessedImage(bytes: optimized, format: format);
  }

  Future<Uint8List> _iterativeCompress(Uint8List bytes) async {
    int quality = 85;
    int maxDimension = 1200;
    Uint8List result = bytes;

    while (result.length > _maxFileSize) {
      final img.Image? original = img.decodeImage(result);
      if (original == null) break;

      int w = original.width;
      int h = original.height;

      if (w > maxDimension || h > maxDimension) {
        if (w > h) {
          w = maxDimension;
          h = (original.height * maxDimension / original.width).round();
        } else {
          h = maxDimension;
          w = (original.width * maxDimension / original.height).round();
        }
      }

      final img.Image resized = img.copyResize(
        original,
        width: w.clamp(100, 10000),
        height: h.clamp(100, 10000),
      );
      final List<int> compressed = img.encodeJpg(
        resized,
        quality: quality.clamp(1, 100),
      );
      result = Uint8List.fromList(compressed);

      quality -= 10;
      if (quality < 30) {
        quality = 85;
        maxDimension = (maxDimension * 0.75).round();
      }

      if (maxDimension < 150) break;
    }

    return result;
  }

  Future<String> uploadGambar(
    ProcessedImage image, {
    void Function(double)? onProgress,
  }) async {
    if (image.bytes.length > _maxFileSize) {
      throw FirebaseException(
        plugin: 'storage',
        code: 'too-large',
        message: 'Ukuran gambar melebihi batas maksimal 1 MB.',
      );
    }

    String ext;
    String contentType;
    switch (image.format) {
      case ImageFormat.png:
        ext = 'png';
        contentType = 'image/png';
        break;
      case ImageFormat.jpeg:
        ext = 'jpg';
        contentType = 'image/jpeg';
        break;
      case ImageFormat.heic:
        ext = 'heic';
        contentType = 'image/heic';
        break;
    }

    final fileName = 'menu_${DateTime.now().millisecondsSinceEpoch}.$ext';
    final ref = _storage.ref().child('menus/$fileName');

    final task = ref.putData(image.bytes, SettableMetadata(contentType: contentType));
    StreamSubscription? sub;
    sub = task.snapshotEvents.listen((TaskSnapshot snap) {
      if (onProgress != null && snap.totalBytes > 0) {
        final p = snap.bytesTransferred / snap.totalBytes;
        onProgress(p.clamp(0.0, 1.0));
      }
    });

    try {
      await task.timeout(const Duration(seconds: 90));
    } finally {
      await sub.cancel();
    }

    try {
      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      if (e.code == 'object-not-found') {
        throw FirebaseException(
          plugin: 'storage',
          code: 'upload-failed',
          message: 'Gambar gagal diupload ke server. Coba lagi.',
        );
      }
      rethrow;
    }
  }

  Future<void> tambahMenu({
    required String nama,
    required int harga,
    required String keterangan,
    required String gambarUrl,
    required String kategori,
  }) async {
    await _firestore.collection('menus').add({
      'nama': nama,
      'harga': harga,
      'keterangan': keterangan,
      'gambarUrl': gambarUrl,
      'kategori': kategori,
    });
  }

  Future<void> hapusMenu(String id) async {
    await _firestore.collection('menus').doc(id).delete();
  }
}
