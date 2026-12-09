
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

class LocalProfileImageService {
  final ImagePicker _imagePicker = ImagePicker();

  static const String _imagePathKey = 'profile_image_path';

  Future<String?> pickAndSaveImage() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (image == null) return null;

    final directory = await getApplicationDocumentsDirectory();

    final savedImage = await File(image.path).copy(
      '${directory.path}/profile_picture.jpg',
    );

    final preferences = await SharedPreferences.getInstance();

    await preferences.setString(
      _imagePathKey,
      savedImage.path,
    );

    return savedImage.path;
  }

  Future<String?> getSavedImagePath() async {
    final preferences = await SharedPreferences.getInstance();

    final imagePath = preferences.getString(_imagePathKey);

    if (imagePath == null || !File(imagePath).existsSync()) {
      return null;
    }

    return imagePath;
  }

  Future<void> removeImage() async {
    final preferences = await SharedPreferences.getInstance();

    final imagePath = preferences.getString(_imagePathKey);

    if (imagePath != null) {
      final imageFile = File(imagePath);

      if (await imageFile.exists()) {
        await imageFile.delete();
      }
    }

    await preferences.remove(_imagePathKey);
  }
}
