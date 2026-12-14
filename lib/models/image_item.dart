import 'package:cloud_firestore/cloud_firestore.dart';

class ImageItem {
  final String id;
  final String name;
  final String url;
  final String publicId;
  final String uploaderId;
  final String uploaderName;
  final DateTime createdAt;

  ImageItem({
    required this.id,
    required this.name,
    required this.url,
    required this.publicId,
    required this.uploaderId,
    required this.uploaderName,
    required this.createdAt,
  });

  factory ImageItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return ImageItem(
      id: doc.id,
      name: d['name'] ?? '',
      url: d['url'] ?? '',
      publicId: d['publicId'] ?? '',
      uploaderId: d['uploaderId'] ?? '',
      uploaderName: d['uploaderName'] ?? 'Unknown',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
