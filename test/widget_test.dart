
// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility that Flutter provides. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studymitra/main.dart';

void main() {
  testWidgets('Verify HomeScreen components', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const StudyGuruApp());

    // Verify that the AppBar title is present.
    expect(find.text('Study Mitra'), findsOneWidget);

    // Verify that the BottomNavigationBar items are present.
    expect(find.byIcon(Icons.note), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);

    expect(find.byIcon(Icons.video_library), findsOneWidget);
    expect(find.text('Videos'), findsOneWidget);

    expect(find.byIcon(Icons.article), findsOneWidget);
    expect(find.text('Papers'), findsOneWidget);

    expect(find.byIcon(Icons.person), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
