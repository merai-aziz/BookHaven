import 'dart:convert';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

class ImageService {
  final ImagePicker _imagePicker;

  ImageService() : _imagePicker = ImagePicker();

  Future<XFile?> pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 60,
      );
      return image;
    } catch (e) {
      print('Erreur sélection image: $e');
      return null;
    }
  }

  Future<String?> imageToBase64(XFile imageFile) async {
    try {
      final Uint8List imageBytes = await imageFile.readAsBytes();
      final String base64Image = base64Encode(imageBytes);
      return base64Image;
    } catch (e) {
      print('Erreur conversion base64: $e');
      return null;
    }
  }

  Uint8List? base64ToImage(String base64String) {
    try {
      return base64Decode(base64String);
    } catch (e) {
      print('Erreur décodage base64: $e');
      return null;
    }
  }

  bool isImageTooLarge(String base64String) {
    return base64String.length > 900000;
  }

  Future<Uint8List> getImageBytes(XFile file) async {
    return await file.readAsBytes();
  }
}