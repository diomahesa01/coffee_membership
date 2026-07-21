import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../models/menu_model.dart';

class MenuService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Stream<QuerySnapshot> getMenus() {
    return _firestore.collection('menus').orderBy('nama').snapshots();
  }

  Future<XFile?> pickGambar() async {
    return await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 75,
    );
  }

  Future<String> uploadGambar(
    File file, {
    void Function(double)? onProgress,
  }) async {
    String fileName = 'menu_${DateTime.now().millisecondsSinceEpoch}.jpg';
    Reference ref = _storage.ref().child('menus/$fileName');

    UploadTask task = ref.putFile(file, SettableMetadata(
      contentType: 'image/jpeg',
    ));
    StreamSubscription? sub;
    sub = task.snapshotEvents.listen((TaskSnapshot snap) {
      if (onProgress != null && snap.totalBytes > 0) {
        double p = snap.bytesTransferred / snap.totalBytes;
        onProgress(p.clamp(0.0, 1.0));
      }
    });

    try {
      await task.timeout(const Duration(seconds: 90));
    } finally {
      await sub.cancel();
    }
    return await ref.getDownloadURL();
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
