import 'package:cloud_firestore/cloud_firestore.dart';

class QuestionModel {
  final String id;
  final String text;
  final List<String> options;
  final int correctOptionIndex;
  final Timestamp createdAt;

  QuestionModel({
    required this.id,
    required this.text,
    required this.options,
    required this.correctOptionIndex,
    required this.createdAt,
  });

  factory QuestionModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return QuestionModel(
      id: doc.id,
      text: data['text'] ?? '',
      options: List<String>.from(data['options'] ?? []),
      correctOptionIndex: data['correctAnswer'] ?? 0,
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }
}
