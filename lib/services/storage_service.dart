import 'dart:convert';
import 'package:image_picker/image_picker.dart';

class StorageService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> pickImageAsBase64(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: source,
      maxWidth: 600,
      maxHeight: 600,
      imageQuality: 50,
    );

    if (pickedFile == null) return null;

    final bytes = await pickedFile.readAsBytes();
    return base64Encode(bytes);
  }
}