import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class ImageService {
  final ImagePicker _picker = ImagePicker();

  Future<XFile?> pickImageFromCamera() async {
    return await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 75,
      maxWidth: 1400,
      maxHeight: 1400,
    );
  }

  Future<String?> uploadReportImage(XFile image) async {
    final ref = FirebaseStorage.instance
        .ref()
        .child('reports')
        .child('${DateTime.now().millisecondsSinceEpoch}.jpg');

    await ref.putFile(File(image.path));
    return await ref.getDownloadURL();
  }
}
