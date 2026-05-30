import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:studymitra/models/live_test_model.dart';
import 'package:studymitra/models/live_test_result_model.dart';

class LiveTestResultsScreen extends StatefulWidget {
  final LiveTestModel test;

  const LiveTestResultsScreen({super.key, required this.test});

  @override
  State<LiveTestResultsScreen> createState() => _LiveTestResultsScreenState();
}

class _LiveTestResultsScreenState extends State<LiveTestResultsScreen> {
  bool _isPublished = false;

   @override
  void initState() {
    super.initState();
    _isPublished = widget.test.isPublished;
  }

  Future<void> _publishResults() async {
    await FirebaseFirestore.instance
        .collection('liveTests')
        .doc(widget.test.id)
        .update({'isPublished': true});
    setState(() {
      _isPublished = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Results for ${widget.test.title}')),
      body: Column(
        children: [
          if (!_isPublished)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton(
                onPressed: _publishResults,
                child: const Text('Publish Results'),
              ),
            ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('liveTestResults')
                  .where('testId', isEqualTo: widget.test.id)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Something went wrong'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final results = snapshot.data!.docs
                    .map((doc) => LiveTestResultModel.fromMap(
                        doc.data() as Map<String, dynamic>, doc.id))
                    .toList();

                return ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final result = results[index];
                    return ListTile(
                      title: Text(result.studentName),
                      subtitle: Text(
                          'Score: ${result.score} - Submitted: ${result.submittedAt.toDate().toLocal()}'),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
