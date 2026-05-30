import 'package:flutter/material.dart';
import 'package:studymitra/screens/live_test/live_tests_screen.dart';
import 'package:studymitra/screens/live_test/check_result_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const LiveTestsScreen(),
                  ),
                );
              },
              child: const Text('Go to Live Tests'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const CheckResultScreen(),
                  ),
                );
              },
              child: const Text('Check Your Result'),
            ),
          ],
        ),
      ),
    );
  }
}
