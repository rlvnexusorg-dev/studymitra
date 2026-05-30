import 'package:cloud_firestore/cloud_firestore.dart';

class LiveTestRegistration {
  final String id;
  final String testId;
  final String studentId;
  final String studentName;
  final String uniqueCode;
  final Timestamp registeredAt;

  LiveTestRegistration({
    required this.id,
    required this.testId,
    required this.studentId,
    required this.studentName,
    required this.uniqueCode,
    required this.registeredAt, required String userId,
  });

  factory LiveTestRegistration.fromMap(Map<String, dynamic> map, String id) {
    return LiveTestRegistration(
      id: id,
      testId: map['testId'] ?? '',
      studentId: map['studentId'] ?? '',
      studentName: map['studentName'] ?? '',
      uniqueCode: map['uniqueCode'] ?? '',
      registeredAt: map['registeredAt'] ?? Timestamp.now(), userId: '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'testId': testId,
      'studentId': studentId,
      'studentName': studentName,
      'uniqueCode': uniqueCode,
      'registeredAt': registeredAt,
    };
  }
}
