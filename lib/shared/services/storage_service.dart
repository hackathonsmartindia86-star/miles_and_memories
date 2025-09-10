import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'dart:typed_data';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadImage(File imageFile, String path) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = ref.putFile(imageFile);
      
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  Future<String> uploadImageData(Uint8List imageData, String path) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = ref.putData(imageData);
      
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload image data: $e');
    }
  }

  Future<void> deleteImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      throw Exception('Failed to delete image: $e');
    }
  }

  Future<String> uploadProfileImage(File imageFile, String userId) async {
    final path = 'profiles/$userId/${DateTime.now().millisecondsSinceEpoch}';
    return await uploadImage(imageFile, path);
  }

  Future<String> uploadStoryImage(File imageFile, String userId) async {
    final path = 'stories/$userId/${DateTime.now().millisecondsSinceEpoch}';
    return await uploadImage(imageFile, path);
  }
}
