import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:studymitra/models/live_test_model.dart';

class AddLiveTestScreen extends StatefulWidget {
  const AddLiveTestScreen({super.key});

  @override
  State<AddLiveTestScreen> createState() => _AddLiveTestScreenState();
}

class _AddLiveTestScreenState extends State<AddLiveTestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subjectController = TextEditingController();
  final _durationController = TextEditingController();

  Future<void> _addLiveTest() async {
    if (_formKey.currentState!.validate()) {
      final newTest = LiveTestModel(
        id: '', // Firestore will generate
        title: _titleController.text,
        subject: _subjectController.text,
        date: DateTime.now(),
        durationInMinutes: int.parse(_durationController.text),
        isPublished: false,
        createdAt: Timestamp.now(),
      );

      await FirebaseFirestore.instance.collection('liveTests').add(newTest.toMap());

      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Live Test'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _subjectController,
                decoration: const InputDecoration(labelText: 'Subject'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a subject';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _durationController,
                decoration: const InputDecoration(labelText: 'Duration (in minutes)'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a duration';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _addLiveTest,
                child: const Text('Add Test'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
