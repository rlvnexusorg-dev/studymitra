import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:studymitra/models/live_test_model.dart';
import 'package:studymitra/screens/live_test/live_test_quiz_screen.dart';
import 'package:studymitra/models/live_test_registration.dart';
import 'package:studymitra/screens/live_test/live_test_result_screen.dart';

class LiveTestsScreen extends StatelessWidget {
  const LiveTestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Tests'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('liveTests').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.warning, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  const Text('No live tests available right now.', style: TextStyle(fontSize: 16, color: Colors.grey)),
                ],
              ),
            );
          }

          final liveTests = snapshot.data!.docs
              .map((doc) =>
                  LiveTestModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
              .toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: liveTests.length,
            itemBuilder: (context, index) {
              return _LiveTestCard(liveTest: liveTests[index]);
            },
          );
        },
      ),
    );
  }
}

class _LiveTestCard extends StatefulWidget {
  final LiveTestModel liveTest;

  const _LiveTestCard({required this.liveTest});

  @override
  State<_LiveTestCard> createState() => _LiveTestCardState();
}

class _LiveTestCardState extends State<_LiveTestCard> {
  bool _isRegistered = false;
  bool _isLoading = true;
  DocumentSnapshot? _result;

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    // Check for registration
    final registrationDoc = await FirebaseFirestore.instance
        .collection('liveTests')
        .doc(widget.liveTest.id)
        .collection('registrations')
        .doc(userId)
        .get();
    
    // Check for result
    final resultDoc = await FirebaseFirestore.instance
        .collection('liveTests')
        .doc(widget.liveTest.id)
        .collection('results')
        .doc(userId)
        .get();

    if (mounted) {
      setState(() {
        _isRegistered = registrationDoc.exists;
        _result = resultDoc.exists ? resultDoc : null;
        _isLoading = false;
      });
    }
  }

  Future<void> _registerForTest() async {
    setState(() => _isLoading = true);
    final userId = FirebaseAuth.instance.currentUser!.uid;
    try {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
      final studentName = userDoc.data()?['name'] ?? 'Anonymous';

      final registration = LiveTestRegistration(
        id: '', 
        userId: userId,
        testId: widget.liveTest.id,
        studentName: studentName,
        studentId: userId,
        uniqueCode: 'REG-${DateTime.now().millisecondsSinceEpoch}',
        registeredAt: Timestamp.now(),
      );

      await FirebaseFirestore.instance
          .collection('liveTests')
          .doc(widget.liveTest.id)
          .collection('registrations')
          .doc(userId)
          .set(registration.toMap());

      if (mounted) setState(() => _isRegistered = true);

    } catch (e) {
       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Registration failed: $e')));
    } finally {
       if(mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: _handleTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.liveTest.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(widget.liveTest.description ?? '', style: TextStyle(color: Colors.grey[600])),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildInfoColumn(Icons.calendar_today, '${widget.liveTest.date.day}/${widget.liveTest.date.month}/${widget.liveTest.date.year}'),
                  _buildInfoColumn(Icons.timer, '${widget.liveTest.durationInMinutes} min'),
                  _buildInfoColumn(Icons.question_answer, '${widget.liveTest.totalQuestions} Qs'),
                ],
              ),
              const SizedBox(height: 16),
               if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else
                _buildActionButton(),
            ],
          ),
        ),
      ),
    );
  }

  void _handleTap() {
    if(_result != null) {
       _navigateToResult();
    } else if (_isRegistered) {
       Navigator.push(context, MaterialPageRoute(builder: (_) => LiveTestQuizScreen(testId: widget.liveTest.id)));
    }
  }
  
  void _navigateToResult() {
      final resultData = _result!.data() as Map<String, dynamic>;
      final answers = (resultData['userAnswers'] as Map<dynamic, dynamic>).map((key, value) => MapEntry(int.parse(key.toString()), value.toString()));

       Navigator.push(context, MaterialPageRoute(builder: (_) => LiveTestResultScreen(
          testId: widget.liveTest.id,
          score: resultData['score'],
          totalQuestions: resultData['totalQuestions'],
          userAnswers: answers,
        )));
  }

  Widget _buildInfoColumn(IconData icon, String text) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).primaryColor, size: 20),
        const SizedBox(height: 4),
        Text(text, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
      ],
    );
  }

  Widget _buildActionButton() {
    if (_result != null) {
      return ElevatedButton.icon(
        icon: const Icon(Icons.bar_chart, color: Colors.white),
        label: const Text("View Result"),
        onPressed: _navigateToResult,
        style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 40)),
      );
    } else if (_isRegistered) {
      return ElevatedButton.icon(
        icon: const Icon(Icons.play_arrow, color: Colors.white),
        label: const Text("Attempt Now"),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LiveTestQuizScreen(testId: widget.liveTest.id))),
        style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 40)),
      );
    } else {
      return ElevatedButton(
        onPressed: _registerForTest,
        style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 40)),
        child: const Text('Register Now'),
      );
    }
  }
}
