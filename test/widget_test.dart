import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studymate/main.dart';

void main() {
  testWidgets('StudyMate app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const StudyMateApp());

    expect(find.text('StudyMate'), findsOneWidget);
  });

 
  testWidgets('Navigate to My Tasks screen', (WidgetTester tester) async {
    await tester.pumpWidget(const StudyMateApp());

    // Make the button visible before tapping
    await tester.ensureVisible(find.text('View my tasks'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('View my tasks'));
    await tester.pumpAndSettle();

    expect(find.text('My Tasks'), findsOneWidget);
    expect(find.text('Flutter Assignment'), findsOneWidget);
    expect(find.text('Database Project'), findsOneWidget);
    expect(find.text('Marketing Revision'), findsOneWidget);
  });

  testWidgets('Open Add Task form', (WidgetTester tester) async {
    await tester.pumpWidget(const StudyMateApp());

    await tester.ensureVisible(find.text('View my tasks'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('View my tasks'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(find.text('Add a new task'), findsOneWidget);
    expect(find.text('Task title'), findsOneWidget);
    expect(find.text('Description'), findsOneWidget);
    expect(find.text('Subject'), findsOneWidget);
    expect(find.text('Save Task'), findsOneWidget);
  });

  testWidgets('Validate required fields in Add Task form',
      (WidgetTester tester) async {
    await tester.pumpWidget(const StudyMateApp());

    await tester.ensureVisible(find.text('View my tasks'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('View my tasks'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save Task'));
    await tester.tap(find.text('Save Task'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter a title'), findsOneWidget);
    expect(find.text('Please enter a description'), findsOneWidget);
    expect(find.text('Please enter a subject'), findsOneWidget);
  });

}
