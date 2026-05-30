import 'package:cloud_firestore/cloud_firestore.dart';

class LectureModel {
  final String id;
  final String title;
  final String? videoUrl;
  final String? pdfUrl;
  final String? duration;
  final String type;
  final int order;
  final Timestamp createdAt;

  LectureModel({
    required this.id,
    required this.title,
    this.videoUrl,
    this.pdfUrl,
    this.duration,
    required this.type,
    required this.order,
    required this.createdAt,
  });

  factory LectureModel.fromMap(Map<String, dynamic> map, String id) {
    return LectureModel(
      id: id,
      title: map['title'] ?? '',
      videoUrl: map['videoUrl'],
      pdfUrl: map['pdfUrl'],
      duration: map['duration'],
      type: map['type'] ?? '',
      order: map['order'] ?? 0,
      createdAt: map['createdAt'] ?? Timestamp.now(),
    );
  }
}
