import 'package:cloud_firestore/cloud_firestore.dart';

class ShortModel {
  final String id;
  final String title;
  final String videoUrl;
  final int viewCount;
  final Timestamp createdAt;
  final String thumbnailUrl;

  ShortModel({
    required this.id,
    required this.title,
    required this.videoUrl,
    required this.viewCount,
    required this.createdAt,
    required this.thumbnailUrl,
  });

  factory ShortModel.fromMap(Map<String, dynamic> map, String id) {
    return ShortModel(
      id: id,
      title: map['title'] ?? '',
      videoUrl: map['videoUrl'] ?? '',
      viewCount: map['viewCount'] ?? 0,
      createdAt: map['createdAt'] ?? Timestamp.now(),
      thumbnailUrl: map['thumbnailUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'videoUrl': videoUrl,
      'viewCount': viewCount,
      'createdAt': createdAt,
      'thumbnailUrl': thumbnailUrl,
    };
  }
}
