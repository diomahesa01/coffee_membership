import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  Future<String?> uploadGambarSlideshow() async {
    // 1. Pilih gambar
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image == null) return null;

    File file = File(image.path);

    try {
      // 2. Tentukan lokasi folder di Storage
      String fileName = 'slideshow_${DateTime.now().millisecondsSinceEpoch}.jpg';
      Reference ref = _storage.ref().child('slideshow/$fileName');

      // 3. Upload
      await ref.putFile(file);

      // 4. Ambil URL
      return await ref.getDownloadURL();
    } catch (e) {
      print("Error upload: $e");
      return null;
    }
  }
}