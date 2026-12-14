import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/image_item.dart';

class FirestoreService {
  final _col = FirebaseFirestore.instance.collection('images');

  Query<Map<String, dynamic>> get _query =>
      _col.orderBy('createdAt', descending: true);

  // READ (live list for the grid)
  Stream<List<ImageItem>> watchImages() =>
      _query.snapshots().map((s) => s.docs.map(ImageItem.fromDoc).toList());

  // LIVE EVENTS: emits only images that were ADDED after the app started
  Stream<ImageItem> watchNewUploads() {
    bool isFirstSnapshot = true; // first snapshot = all existing docs, ignore it
    return _query.snapshots().expand((snap) {
      if (isFirstSnapshot) {
        isFirstSnapshot = false;
        return <ImageItem>[];
      }
      return snap.docChanges
          .where((c) =>
              c.type == DocumentChangeType.added &&
              !c.doc.metadata.hasPendingWrites)
          .map((c) => ImageItem.fromDoc(c.doc));
    });
  }

  // CREATE
  Future<void> add({
    required String name,
    required String url,
    required String publicId,
    required String uploaderId,
    required String uploaderName,
  }) =>
      _col.add({
        'name': name,
        'url': url,
        'publicId': publicId,
        'uploaderId': uploaderId,
        'uploaderName': uploaderName,
        'createdAt': FieldValue.serverTimestamp(),
      });

  // UPDATE
  Future<void> rename(String id, String newName) =>
      _col.doc(id).update({'name': newName});

  // DELETE
  Future<void> delete(String id) => _col.doc(id).delete();
}
