import 'package:cloud_firestore/cloud_firestore.dart';

class QuizModel {
  final String id;
  final String title;
  final int questionCount;
  final Timestamp createdAt;

  QuizModel({
    required this.id,
    required this.title,
    required this.questionCount,
    required this.createdAt,
  });

  factory QuizModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return QuizModel(
      id: doc.id,
      title: data['title'] ?? '',
      questionCount: data['questionCount'] ?? 0,
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }
}
