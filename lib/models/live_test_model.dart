import 'package:cloud_firestore/cloud_firestore.dart';

class LiveTestModel {
  final String id;
  final String title;
  final String subject;
  final DateTime date;
  final int durationInMinutes;
  final bool isPublished;
  final Timestamp createdAt;

  LiveTestModel({
    required this.id,
    required this.title,
    required this.subject,
    required this.date,
    required this.durationInMinutes,
    this.isPublished = false,
    required this.createdAt,
  });

  factory LiveTestModel.fromMap(Map<String, dynamic> map, String id) {
    return LiveTestModel(
      id: id,
      title: map['title'] ?? '',
      subject: map['subject'] ?? '',
      date: map['date'] != null ? (map['date'] as Timestamp).toDate() : DateTime.now(),
      durationInMinutes: map['durationInMinutes'] ?? 0,
      isPublished: map['isPublished'] ?? false,
      createdAt: map['createdAt'] ?? Timestamp.now(),
    );
  }

  Null get startTime => null;

  Null get totalQuestions => null;

  String? get description => null;

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subject': subject,
      'date': Timestamp.fromDate(date),
      'durationInMinutes': durationInMinutes,
      'isPublished': isPublished,
      'createdAt': createdAt,
    };
  }
}
