import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String?> uploadProfilePhoto(File file, String userId) async {
    try {
      final ref = _storage
          .ref()
          .child('profile_photos')
          .child(userId)
          .child('${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(file);
      return await ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }

  Future<String?> uploadListingImage(File file, {String? listingId}) async {
    try {
      final path = listingId ?? 'draft';
      final ref = _storage
          .ref()
          .child('listing_images')
          .child(path)
          .child('${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(file);
      return await ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }
}
