class LiveTestQuestionModel {
  final String id;
  final String question;
  final List<String> options;
  final String correctAnswer;

  LiveTestQuestionModel({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswer,
  });

  factory LiveTestQuestionModel.fromMap(Map<String, dynamic> map, String id) {
    return LiveTestQuestionModel(
      id: id,
      question: map['question'] ?? '',
      options: List<String>.from(map['options'] ?? []),
      correctAnswer: map['correctAnswer'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'question': question,
      'options': options,
      'correctAnswer': correctAnswer,
    };
  }
}
