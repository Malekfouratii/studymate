
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studymate/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> setTestScreenSize(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1200);
    tester.view.devicePixelRatio = 1;

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  Future<void> openTasksScreen(WidgetTester tester) async {
    await tester.pumpWidget(const StudyMateApp());

    await tester.tap(find.text('View my tasks'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> openAddTaskForm(WidgetTester tester) async {
    final fab = tester.widget<FloatingActionButton>(
      find.byType(FloatingActionButton),
    );

    fab.onPressed!();
    await tester.pumpAndSettle();
  }

  testWidgets('StudyMate app starts', (WidgetTester tester) async {
    await setTestScreenSize(tester);
    await tester.pumpWidget(const StudyMateApp());

    expect(find.text('StudyMate'), findsOneWidget);
  });

  testWidgets('Navigate to My Tasks screen', (WidgetTester tester) async {
    await setTestScreenSize(tester);
    await openTasksScreen(tester);

    expect(find.text('My Tasks'), findsOneWidget);
    expect(find.text('Flutter Assignment'), findsOneWidget);
    expect(find.text('Database Project'), findsOneWidget);
    expect(find.text('Marketing Revision'), findsOneWidget);
  });

  testWidgets('Open Add Task form', (WidgetTester tester) async {
    await setTestScreenSize(tester);
    await openTasksScreen(tester);
    await openAddTaskForm(tester);

    expect(find.text('Add a new task'), findsOneWidget);
    expect(find.text('Task title'), findsOneWidget);
    expect(find.text('Description'), findsOneWidget);
    expect(find.text('Subject'), findsOneWidget);
    expect(find.text('Save Task'), findsOneWidget);
  });

  testWidgets(
    'Validate required fields in Add Task form',
    (WidgetTester tester) async {
      await setTestScreenSize(tester);
      await openTasksScreen(tester);
      await openAddTaskForm(tester);

      await tester.ensureVisible(find.text('Save Task'));
      await tester.tap(find.text('Save Task'));
      await tester.pump();

      expect(find.text('Please enter a title'), findsOneWidget);
      expect(find.text('Please enter a description'), findsOneWidget);
      expect(find.text('Please enter a subject'), findsOneWidget);
    },
  );
}
