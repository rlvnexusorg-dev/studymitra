import 'package:cloud_firestore/cloud_firestore.dart';

class LiveTestResultModel {
  final String id;
  final String testId;
  final String studentId;
  final String studentName;
  final Map<String, String> answers;
  final int score;
  final Timestamp submittedAt;

  LiveTestResultModel({
    required this.id,
    required this.testId,
    required this.studentId,
    required this.studentName,
    required this.answers,
    required this.score,
    required this.submittedAt,
  });

  factory LiveTestResultModel.fromMap(Map<String, dynamic> map, String id) {
    return LiveTestResultModel(
      id: id,
      testId: map['testId'] ?? '',
      studentId: map['studentId'] ?? '',
      studentName: map['studentName'] ?? '',
      answers: Map<String, String>.from(map['answers'] ?? {}),
      score: map['score']?.toInt() ?? 0,
      submittedAt: map['submittedAt'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'testId': testId,
      'studentId': studentId,
      'studentName': studentName,
      'answers': answers,
      'score': score,
      'submittedAt': submittedAt,
    };
  }
}
