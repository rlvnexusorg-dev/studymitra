import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/quiz_model.dart';
import '../../models/question_model.dart';

class AddQuizScreen extends StatefulWidget {
  final String courseId;
  final QuizModel? quiz;

  const AddQuizScreen({super.key, required this.courseId, this.quiz});

  @override
  State<AddQuizScreen> createState() => _AddQuizScreenState();
}

class _AddQuizScreenState extends State<AddQuizScreen> {
  final _quizTitleController = TextEditingController();
  final List<_QuestionData> _questions = [];
  bool _isLoading = false;
  bool get _isEditMode => widget.quiz != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      _quizTitleController.text = widget.quiz!.title;
      _loadQuestions();
    }
  }

  Future<void> _loadQuestions() async {
    if (!_isEditMode) return;
    setState(() => _isLoading = true);
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('courses')
          .doc(widget.courseId)
          .collection('quizzes')
          .doc(widget.quiz!.id)
          .collection('questions')
          .orderBy('order')
          .get();

      final loadedQuestions = snapshot.docs.map((doc) {
        final question = QuestionModel.fromSnapshot(doc);
        return _QuestionData.fromModel(question);
      }).toList();

      setState(() {
        _questions.addAll(loadedQuestions);
      });
    } catch (e) {
      _showSnack("Error loading questions: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _addQuestion() {
    setState(() {
      _questions.add(_QuestionData());
    });
  }

  void _removeQuestion(int index) {
    setState(() => _questions.removeAt(index));
  }

  Future<void> _saveOrUpdateQuiz() async {
    if (_quizTitleController.text.isEmpty) {
      _showSnack("Quiz title is required!");
      return;
    }
    if (_questions.isEmpty) {
      _showSnack("Add at least one question!");
      return;
    }

    // Validation
    for (int i = 0; i < _questions.length; i++) {
      final q = _questions[i];
      if (q.questionController.text.isEmpty) {
        _showSnack("Question ${i + 1}'s text is empty!");
        return;
      }
      for (int j = 0; j < q.optionControllers.length; j++) {
        if (q.optionControllers[j].text.isEmpty) {
          _showSnack("Option ${j + 1} for Question ${i + 1} is empty!");
          return;
        }
      }
    }

    setState(() => _isLoading = true);

    try {
      final quizData = {
        'title': _quizTitleController.text.trim(),
        'questionCount': _questions.length,
        'createdAt': _isEditMode ? widget.quiz!.createdAt : Timestamp.now(),
      };

      DocumentReference quizRef;
      if (_isEditMode) {
        quizRef = FirebaseFirestore.instance
            .collection('courses')
            .doc(widget.courseId)
            .collection('quizzes')
            .doc(widget.quiz!.id);
        await quizRef.update(quizData);

        // Clear existing questions before updating
        final existingQuestions = await quizRef.collection('questions').get();
        for (var doc in existingQuestions.docs) {
          await doc.reference.delete();
        }
      } else {
        quizRef = await FirebaseFirestore.instance
            .collection('courses')
            .doc(widget.courseId)
            .collection('quizzes')
            .add(quizData);
      }

      // Save each question
      for (int i = 0; i < _questions.length; i++) {
        final q = _questions[i];
        await quizRef.collection('questions').doc(i.toString()).set({
          'text': q.questionController.text.trim(),
          'options': q.optionControllers.map((c) => c.text.trim()).toList(),
          'correctAnswer': q.correctAnswer,
          'order': i,
          'createdAt': Timestamp.now(),
        });
      }

      if (mounted) {
        _showSnack("Quiz ${_isEditMode ? 'updated' : 'saved'} successfully! ✅",
            isSuccess: true);
        Navigator.pop(context, true);
      }
    } catch (e) {
      _showSnack("Error: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnack(String msg, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isSuccess ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6C63FF),
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          _isEditMode ? "Edit Quiz" : "Add Quiz",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: _isLoading ? null : _saveOrUpdateQuiz,
              icon: _isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : Icon(_isEditMode ? Icons.update : Icons.save,
                      color: Colors.white),
              label: Text(
                _isEditMode ? "Update" : "Save",
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _quizTitleController,
              decoration: InputDecoration(
                labelText: "Quiz Title",
                hintText: "e.g., Chapter 1 Quiz",
                prefixIcon: const Icon(Icons.quiz),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("${_questions.length} Questions",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                TextButton.icon(
                  onPressed: _addQuestion,
                  icon: const Icon(Icons.add_circle, color: Color(0xFF6C63FF)),
                  label: const Text("Add Question",
                      style: TextStyle(color: Color(0xFF6C63FF))),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading && _questions.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : _questions.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.quiz_outlined,
                                size: 80, color: Colors.grey),
                            const SizedBox(height: 16),
                            const Text(
                                "No questions yet.\nAdd one from above!",
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey)),
                            const SizedBox(height: 24),
                            ElevatedButton.icon(
                              onPressed: _addQuestion,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF6C63FF),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.add),
                              label: const Text("Add First Question"),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _questions.length,
                        itemBuilder: (context, index) {
                          return _QuestionCard(
                            index: index,
                            data: _questions[index],
                            onRemove: () => _removeQuestion(index),
                            onUpdate: () => setState(() {}),
                          );
                        },
                      ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        color: Colors.white,
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: _isLoading ? null : _saveOrUpdateQuiz,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            icon: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                : Icon(_isEditMode ? Icons.update : Icons.save),
            label: Text(
              _isLoading
                  ? "Saving..."
                  : (_isEditMode ? "Update Quiz" : "Save Quiz"),
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuestionData {
  final TextEditingController questionController;
  final List<TextEditingController> optionControllers;
  int correctAnswer;

  _QuestionData()
      : questionController = TextEditingController(),
        optionControllers = List.generate(4, (_) => TextEditingController()),
        correctAnswer = 0;

  _QuestionData.fromModel(QuestionModel model)
      : questionController = TextEditingController(text: model.text),
        optionControllers =
            model.options.map((opt) => TextEditingController(text: opt)).toList(),
        correctAnswer = model.correctOptionIndex;
}

class _QuestionCard extends StatefulWidget {
  final int index;
  final _QuestionData data;
  final VoidCallback onRemove;
  final VoidCallback onUpdate;

  const _QuestionCard(
      {required this.index,
      required this.data,
      required this.onRemove,
      required this.onUpdate});

  @override
  State<_QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<_QuestionCard> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF6C63FF).withOpacity(0.05),
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16), topRight: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                          color: Color(0xFF6C63FF), shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: Text("${widget.index + 1}",
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13)),
                    ),
                    const SizedBox(width: 8),
                    const Text("Question",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF6C63FF))),
                  ],
                ),
                IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: widget.onRemove),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: widget.data.questionController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: "Question Text",
                    hintText: "e.g., What is Flutter?",
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 16),
                const Row(
                  children: [
                    Icon(Icons.checklist, size: 18, color: Color(0xFF6C63FF)),
                    SizedBox(width: 6),
                    Text(
                        "Options - Click radio to select correct answer",
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 8),
                ...List.generate(4, (i) {
                  final isCorrect = widget.data.correctAnswer == i;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: isCorrect ? Colors.green : Colors.grey.shade300,
                          width: isCorrect ? 1.5 : 1),
                      color: isCorrect ? Colors.green.withOpacity(0.03) : null,
                    ),
                    child: Row(
                      children: [
                        Radio<int>(
                          value: i,
                          groupValue: widget.data.correctAnswer,
                          activeColor: Colors.green,
                          onChanged: (val) {
                            setState(() => widget.data.correctAnswer = val!); 
                            widget.onUpdate();
                          },
                        ),
                        Container(
                          width: 24, height: 24,
                          decoration: BoxDecoration(color: isCorrect ? Colors.green : Colors.grey.shade200, shape: BoxShape.circle),
                          alignment: Alignment.center,
                          child: Text(String.fromCharCode(65 + i), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: isCorrect ? Colors.white : Colors.grey)),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: widget.data.optionControllers[i],
                            decoration: InputDecoration(hintText: "Option ${String.fromCharCode(65 + i)}", border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(vertical: 12)),
                          ),
                        ),
                        if (isCorrect) const Padding(padding: EdgeInsets.only(right: 8), child: Icon(Icons.check_circle, color: Colors.green, size: 20)),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
