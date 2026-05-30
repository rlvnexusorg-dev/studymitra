import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:studymitra/models/live_test_question_model.dart';
import 'package:studymitra/screens/live_test/live_test_result_screen.dart';

class LiveTestQuizScreen extends StatefulWidget {
  final String testId;

  const LiveTestQuizScreen({super.key, required this.testId});

  @override
  State<LiveTestQuizScreen> createState() => _LiveTestQuizScreenState();
}

class _LiveTestQuizScreenState extends State<LiveTestQuizScreen> {
  int _currentQuestionIndex = 0;
  // Store answers as Map<String, String> for Firestore compatibility
  final Map<String, String> _userAnswers = {};

  Future<void> _submitTest(List<LiveTestQuestionModel> questions) async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    int score = 0;
    for (int i = 0; i < questions.length; i++) {
      // Use index as key for user answers map
      if (_userAnswers[i.toString()] == questions[i].correctAnswer) {
        score++;
      }
    }

    // Save the result to Firestore
    await FirebaseFirestore.instance
        .collection('liveTests')
        .doc(widget.testId)
        .collection('results')
        .doc(userId)
        .set({
      'userId': userId,
      'testId': widget.testId,
      'score': score,
      'totalQuestions': questions.length,
      'userAnswers': _userAnswers,
      'submittedAt': Timestamp.now(),
    });

    // Navigate to the result screen
    if (mounted) {
      // Convert answers back to Map<int, String> for the result screen
      final Map<int, String> answersForScreen = _userAnswers.map(
        (key, value) => MapEntry(int.parse(key), value),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => LiveTestResultScreen(
            testId: widget.testId,
            score: score,
            totalQuestions: questions.length,
            userAnswers: answersForScreen,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Quiz')),
      body: FutureBuilder<QuerySnapshot>(
        future: FirebaseFirestore.instance
            .collection('liveTests')
            .doc(widget.testId)
            .collection('questions')
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No questions found for this test.'));
          }

          final questions = snapshot.data!.docs
              .map((doc) => LiveTestQuestionModel.fromMap(
                  doc.data() as Map<String, dynamic>, doc.id))
              .toList();

          final question = questions[_currentQuestionIndex];

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Q${_currentQuestionIndex + 1}: ${question.question}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              ...question.options.map((option) {
                return RadioListTile<String>(
                  title: Text(option),
                  value: option,
                  // Use index as key for user answers map
                  groupValue: _userAnswers[_currentQuestionIndex.toString()],
                  onChanged: (value) {
                    setState(() {
                      if (value != null) {
                        // Use index as key for user answers map
                        _userAnswers[_currentQuestionIndex.toString()] = value;
                      }
                    });
                  },
                );
              }),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (_currentQuestionIndex > 0)
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _currentQuestionIndex--;
                          });
                        },
                        child: const Text('Previous'),
                      ),
                    const Spacer(), // Pushes buttons to the edges
                    if (_currentQuestionIndex < questions.length - 1)
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _currentQuestionIndex++;
                          });
                        },
                        child: const Text('Next'),
                      )
                    else
                      ElevatedButton(
                        onPressed: () => _submitTest(questions),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        child: const Text('Submit Test'),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
