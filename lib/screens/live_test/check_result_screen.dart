import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:studymitra/models/live_test_registration.dart';
import 'package:studymitra/models/live_test_result_model.dart';
import 'package:studymitra/models/live_test_model.dart';

class CheckResultScreen extends StatefulWidget {
  const CheckResultScreen({super.key});

  @override
  State<CheckResultScreen> createState() => _CheckResultScreenState();
}

class _CheckResultScreenState extends State<CheckResultScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  LiveTestResultModel? _result;
  String? _error;

  Future<void> _checkResult() async {
    if (_formKey.currentState!.validate()) {
      final code = _codeController.text;

      // Find the registration with the given code
      final registrationQuery = await FirebaseFirestore.instance
          .collection('liveTestRegistrations')
          .where('uniqueCode', isEqualTo: code)
          .limit(1)
          .get();

      if (registrationQuery.docs.isEmpty) {
        setState(() {
          _error = 'Invalid code';
          _result = null;
        });
        return;
      }

      final registration = LiveTestRegistration.fromMap(
          registrationQuery.docs.first.data(), registrationQuery.docs.first.id);

      // Find the corresponding test to check if results are published
      final testDoc = await FirebaseFirestore.instance
          .collection('liveTests')
          .doc(registration.testId)
          .get();
      
      if (!testDoc.exists) {
         setState(() {
          _error = 'Test not found';
          _result = null;
        });
        return;
      }

      final test = LiveTestModel.fromMap(testDoc.data()!, testDoc.id);

      if (!test.isPublished) {
        setState(() {
          _error = 'Results are not yet published for this test.';
          _result = null;
        });
        return;
      }

      // Find the result
      final resultQuery = await FirebaseFirestore.instance
          .collection('liveTestResults')
          .where('testId', isEqualTo: registration.testId)
          .where('studentId', isEqualTo: registration.studentId)
          .limit(1)
          .get();

      if (resultQuery.docs.isEmpty) {
        setState(() {
          _error = 'Result not found';
          _result = null;
        });
        return;
      }

      setState(() {
        _result = LiveTestResultModel.fromMap(
            resultQuery.docs.first.data(), resultQuery.docs.first.id);
        _error = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Check Your Result')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _codeController,
                    decoration: const InputDecoration(labelText: 'Enter your unique code'),
                    validator: (value) =>
                        value!.isEmpty ? 'Please enter a code' : null,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _checkResult,
                    child: const Text('Check Result'),
                  ),
                ],
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 20.0),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            if (_result != null)
              Padding(
                padding: const EdgeInsets.only(top: 20.0),
                child: Column(
                  children: [
                    Text('Name: ${_result!.studentName}'),
                    Text('Score: ${_result!.score}'),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
