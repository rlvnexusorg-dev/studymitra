import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:studymitra/models/live_test_question_model.dart';

class AddQuestionScreen extends StatefulWidget {
  final String testId;

  const AddQuestionScreen({super.key, required this.testId});

  @override
  State<AddQuestionScreen> createState() => _AddQuestionScreenState();
}

class _AddQuestionScreenState extends State<AddQuestionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final _option1Controller = TextEditingController();
  final _option2Controller = TextEditingController();
  final _option3Controller = TextEditingController();
  final _option4Controller = TextEditingController();
  String? _correctAnswer;

  @override
  void initState() {
    super.initState();
    // Add listeners to rebuild the dropdown when options change
    _option1Controller.addListener(_updateDropdown);
    _option2Controller.addListener(_updateDropdown);
    _option3Controller.addListener(_updateDropdown);
    _option4Controller.addListener(_updateDropdown);
  }

  @override
  void dispose() {
    // Remove listeners to prevent memory leaks
    _option1Controller.removeListener(_updateDropdown);
    _option2Controller.removeListener(_updateDropdown);
    _option3Controller.removeListener(_updateDropdown);
    _option4Controller.removeListener(_updateDropdown);

    _questionController.dispose();
    _option1Controller.dispose();
    _option2Controller.dispose();
    _option3Controller.dispose();
    _option4Controller.dispose();
    super.dispose();
  }

  void _updateDropdown() {
    // If the currently selected correct answer is no longer in the options list
    // (e.g., the text was changed), reset it.
    final options = [
      _option1Controller.text,
      _option2Controller.text,
      _option3Controller.text,
      _option4Controller.text,
    ].where((option) => option.isNotEmpty).toList();

    if (_correctAnswer != null && !options.contains(_correctAnswer)) {
      _correctAnswer = null;
    }

    setState(() {}); // Trigger a rebuild
  }

  Future<void> _addQuestion() async {
    if (_formKey.currentState!.validate()) {
      if (_correctAnswer == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select the correct answer')),
        );
        return;
      }

      final newQuestion = LiveTestQuestionModel(
        id: '', // Firestore will generate
        question: _questionController.text,
        options: [
          _option1Controller.text,
          _option2Controller.text,
          _option3Controller.text,
          _option4Controller.text,
        ],
        correctAnswer: _correctAnswer!,
      );

      // Transaction to add question and update count
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final testRef =
            FirebaseFirestore.instance.collection('liveTests').doc(widget.testId);

        // Add the new question
        final newQuestionRef = testRef.collection('questions').doc();
        transaction.set(newQuestionRef, newQuestion.toMap());

        // Update the totalQuestions count
        transaction.update(testRef, {
          'totalQuestions': FieldValue.increment(1),
        });
      });

      _formKey.currentState!.reset();
      _questionController.clear();
      _option1Controller.clear();
      _option2Controller.clear();
      _option3Controller.clear();
      _option4Controller.clear();
      setState(() {
        _correctAnswer = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Question added successfully!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Questions')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _questionController,
                        decoration: const InputDecoration(labelText: 'Question'),
                        validator: (value) =>
                            value!.isEmpty ? 'Please enter a question' : null,
                      ),
                      TextFormField(
                        controller: _option1Controller,
                        decoration: const InputDecoration(labelText: 'Option 1'),
                        validator: (value) =>
                            value!.isEmpty ? 'Please enter an option' : null,
                      ),
                      TextFormField(
                        controller: _option2Controller,
                        decoration: const InputDecoration(labelText: 'Option 2'),
                        validator: (value) =>
                            value!.isEmpty ? 'Please enter an option' : null,
                      ),
                      TextFormField(
                        controller: _option3Controller,
                        decoration: const InputDecoration(labelText: 'Option 3'),
                        validator: (value) =>
                            value!.isEmpty ? 'Please enter an option' : null,
                      ),
                      TextFormField(
                        controller: _option4Controller,
                        decoration: const InputDecoration(labelText: 'Option 4'),
                        validator: (value) =>
                            value!.isEmpty ? 'Please enter an option' : null,
                      ),
                      const SizedBox(height: 20),
                      DropdownButtonFormField<String>(
                        initialValue: _correctAnswer,
                        hint: const Text('Select Correct Answer'),
                        items: [
                          _option1Controller.text,
                          _option2Controller.text,
                          _option3Controller.text,
                          _option4Controller.text,
                        ]
                            .where((option) => option.isNotEmpty)
                            .map((option) =>
                                DropdownMenuItem(value: option, child: Text(option)))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            _correctAnswer = value;
                          });
                        },
                        validator: (value) =>
                            value == null ? 'Please select an answer' : null,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _addQuestion,
                        child: const Text('Add Question'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(),
            const Text('Existing Questions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('liveTests')
                    .doc(widget.testId)
                    .collection('questions')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text('Something went wrong'));
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final questions = snapshot.data!.docs
                      .map((doc) => LiveTestQuestionModel.fromMap(
                          doc.data() as Map<String, dynamic>, doc.id))
                      .toList();

                  return ListView.builder(
                    itemCount: questions.length,
                    itemBuilder: (context, index) {
                      final question = questions[index];
                      return ListTile(
                        title: Text(question.question),
                        subtitle:
                            Text('Correct Answer: ${question.correctAnswer}'),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
