import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:studymitra/models/live_test_question_model.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class LiveTestResultScreen extends StatelessWidget {
  final String testId;
  final int score;
  final int totalQuestions;
  final Map<int, String> userAnswers;

  const LiveTestResultScreen({
    super.key,
    required this.testId,
    required this.score,
    required this.totalQuestions,
    required this.userAnswers,
  });

  Future<Uint8List> _generatePdf(List<LiveTestQuestionModel> questions) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Header(text: 'Test Result', level: 0),
          pw.Text('Score: $score / $totalQuestions', style: pw.TextStyle(fontSize: 20)),
          pw.SizedBox(height: 20),
          pw.Text('Questions & Answers:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          ...questions.asMap().entries.map((entry) {
            final index = entry.key;
            final question = entry.value;
            final userAnswer = userAnswers[index];
            final isCorrect = userAnswer == question.correctAnswer;

            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Q${index + 1}: ${question.question}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text('Your Answer: $userAnswer', style: pw.TextStyle(color: isCorrect ? PdfColors.green : PdfColors.red)),
                if (!isCorrect) pw.Text('Correct Answer: ${question.correctAnswer}', style: pw.TextStyle(color: PdfColors.green)),
                pw.SizedBox(height: 10),
              ],
            );
          }),
        ],
      ),
    );

    return pdf.save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Result'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () async {
              final questions = await _getQuestions();
              final pdfData = await _generatePdf(questions);
              await Printing.sharePdf(bytes: pdfData, filename: 'test_result.pdf');
            },
          ),
        ],
      ),
      body: FutureBuilder<List<LiveTestQuestionModel>>(
        future: _getQuestions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No questions found.'));
          }

          final questions = snapshot.data!;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const Text('Your Score', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        Text('$score / $totalQuestions', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.green)),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: questions.length,
                  itemBuilder: (context, index) {
                    final question = questions[index];
                    final userAnswer = userAnswers[index];
                    final isCorrect = userAnswer == question.correctAnswer;

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Q${index + 1}: ${question.question}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Text('Your Answer: $userAnswer', style: TextStyle(color: isCorrect ? Colors.green : Colors.red)),
                            if (!isCorrect)
                              Text('Correct Answer: ${question.correctAnswer}', style: const TextStyle(color: Colors.green)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<List<LiveTestQuestionModel>> _getQuestions() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('liveTests')
        .doc(testId)
        .collection('questions')
        .get();
    return snapshot.docs
        .map((doc) => LiveTestQuestionModel.fromMap(doc.data(), doc.id))
        .toList();
  }
}
