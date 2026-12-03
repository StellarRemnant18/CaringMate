
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

class ProfilePhotoService {
  ProfilePhotoService({
    ImagePicker? imagePicker,
    FirebaseFirestore? firestore,
  }) : _imagePicker = imagePicker ?? ImagePicker(),
       _firestore = firestore;

  static const int maxPhotoBytes = 900 * 1024;

  final ImagePicker _imagePicker;
  final FirebaseFirestore? _firestore;

  FirebaseFirestore get _database =>
      _firestore ?? FirebaseFirestore.instance;

  Future<File?> pickFromGallery() async {
    final image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 50,
    );

    if (image == null) return null;

    final file = File(image.path);

    if (await file.length() > maxPhotoBytes) {
      throw const ProfilePhotoException(
        'Please choose a photo smaller than 1 MB.',
      );
    }

    return file;
  }

  Future<void> upload({
    required String userId,
    required File imageFile,
  }) async {
    final bytes = await imageFile.readAsBytes();

    if (bytes.length > maxPhotoBytes) {
      throw const ProfilePhotoException(
        'Please choose a photo smaller than 1 MB.',
      );
    }

    final isPng = imageFile.path.toLowerCase().endsWith('.png');

    final photoRef = _database
        .collection('users')
        .doc(userId)
        .collection('profile')
        .doc('photo');

    await photoRef.set({
      'image': Blob(bytes),
      'contentType': isPng ? 'image/png' : 'image/jpeg',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<Uint8List?> getPhoto(String userId) async {
    final photoRef = _database
        .collection('users')
        .doc(userId)
        .collection('profile')
        .doc('photo');

    final snapshot = await photoRef.get();

    if (!snapshot.exists) return null;

    final image = snapshot.data()?['image'];

    if (image is Blob) return image.bytes;

    return null;
  }

  Future<void> deletePhoto(String userId) async {
    await _database
        .collection('users')
        .doc(userId)
        .collection('profile')
        .doc('photo')
        .delete();
  }
}

class ProfilePhotoException implements Exception {
  const ProfilePhotoException(this.message);

  final String message;

  @override
  String toString() => message;
}
