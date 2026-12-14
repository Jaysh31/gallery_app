import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/image_item.dart';
import '../services/cloudinary_service.dart';
import '../services/firestore_service.dart';

class GalleryProvider extends ChangeNotifier {
  final _cloudinary = CloudinaryService();
  final _firestore = FirestoreService();
  final _picker = ImagePicker();

  late final Stream<List<ImageItem>> images = _firestore.watchImages();
  Stream<ImageItem> get newUploads => _firestore.watchNewUploads();

  File? pickedImage;
  bool isUploading = false;

  Future<void> pick(ImageSource source) async {
    final x = await _picker.pickImage(source: source, imageQuality: 85);
    if (x != null) {
      pickedImage = File(x.path);
      notifyListeners();
    }
  }

  void clearPicked() {
    pickedImage = null;
    notifyListeners();
  }

  Future<String?> submit(String name, String uid, String username) async {
    if (pickedImage == null) return 'Please select an image';
    if (name.trim().isEmpty) return 'Please enter a reference name';

    isUploading = true;
    notifyListeners();
    try {
      final r = await _cloudinary.upload(pickedImage!);
      await _firestore.add(
        name: name.trim(),
        url: r.url,
        publicId: r.publicId,
        uploaderId: uid,
        uploaderName: username,
      );
      pickedImage = null;
      return null;
    } catch (e) {
      return 'Upload failed: $e';
    } finally {
      isUploading = false;
      notifyListeners();
    }
  }

  Future<void> rename(String id, String name) => _firestore.rename(id, name);
  Future<void> delete(String id) => _firestore.delete(id);
}
