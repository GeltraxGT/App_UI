import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_ui/screens/parent_homework.dart';
import 'package:school_app_ui/screens/parent_notifications.dart';
import 'package:school_app_ui/screens/parent_results.dart';

/// Phone-sized test viewport (390x844 logical, 2x DPR), like
/// test/school_test.dart. Each screen is pumped on its own, above no
/// shell — the parent wires these screens into main.dart.
Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(home: screen));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Homework list shows all four rows and the footer',
      (tester) async {
    await pumpScreen(tester, const HomeworkScreen());

    expect(find.text('Homework'), findsOneWidget);
    expect(find.text('Riya Singh · Class 8 • Section A'), findsOneWidget);
    expect(find.text('Algebra: Linear equations'), findsOneWidget);
    expect(find.text('Write a paragraph on Diwali'), findsOneWidget);
    expect(find.text('Solar System model notes'), findsOneWidget);
    expect(
      find.text('Read Chapter 5 — The French Revolution'),
      findsOneWidget,
    );
    expect(find.text('Showing 4 of 4 · Pull to refresh'), findsOneWidget);
  });

  testWidgets('Homework filter chips filter the list', (tester) async {
    await pumpScreen(tester, const HomeworkScreen());

    await tester.tap(find.widgetWithText(ChoiceChip, 'Overdue'));
    await tester.pumpAndSettle();
    expect(find.text('Solar System model notes'), findsOneWidget);
    expect(find.text('Algebra: Linear equations'), findsNothing);
    expect(find.text('Showing 1 of 4 · Pull to refresh'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Done'));
    await tester.pumpAndSettle();
    expect(
      find.text('Read Chapter 5 — The French Revolution'),
      findsOneWidget,
    );
    expect(find.text('Solar System model notes'), findsNothing);
    expect(find.text('Showing 1 of 4 · Pull to refresh'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Due'));
    await tester.pumpAndSettle();
    expect(find.text('Algebra: Linear equations'), findsOneWidget);
    expect(find.text('Write a paragraph on Diwali'), findsOneWidget);
    expect(find.text('Showing 2 of 4 · Pull to refresh'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    expect(find.text('Showing 4 of 4 · Pull to refresh'), findsOneWidget);
  });

  testWidgets('Tapping a homework row opens its detail', (tester) async {
    await pumpScreen(tester, const HomeworkScreen());

    await tester.tap(find.text('Algebra: Linear equations'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeworkDetailScreen), findsOneWidget);
    expect(find.text('Linear-Equations-Worksheet.pdf'), findsOneWidget);
    expect(find.text('2 pages · 1.2 MB'), findsOneWidget);
    expect(
      find.text(
        'Solve all problems from Exercise 4.2 (Q1–Q10) in your maths notebook. Show each step clearly and draw the graph for Q8. Bring your notebook to class on Friday for checking.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Tapping the attachment shows the mock Opening snackbar',
      (tester) async {
    await pumpScreen(tester, const HomeworkScreen());

    await tester.tap(find.text('Algebra: Linear equations'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Linear-Equations-Worksheet.pdf'));
    await tester.pump();

    expect(find.text('Opening…'), findsOneWidget);
  });

  testWidgets('Rows without an attachment show no attachment section',
      (tester) async {
    await pumpScreen(tester, const HomeworkScreen());

    await tester.tap(find.text('Write a paragraph on Diwali'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeworkDetailScreen), findsOneWidget);
    expect(find.text('Attachment'), findsNothing);
    expect(
      find.text('Write a paragraph on Diwali in your English notebook.'),
      findsOneWidget,
    );
  });

  testWidgets('Results screen shows the trend card and three exam rows',
      (tester) async {
    await pumpScreen(tester, const ResultsScreen());

    expect(find.text('Results'), findsOneWidget);
    expect(find.text('Performance trend'), findsOneWidget);
    expect(find.text('82%'), findsWidgets);
    expect(find.text('+14.0 pts'), findsOneWidget);
    expect(find.text('latest · Half Yearly'), findsOneWidget);
    expect(find.text('Half Yearly Exam'), findsOneWidget);
    expect(find.text('Unit Test 2'), findsOneWidget);
    expect(find.text('Mid-Term Exam'), findsOneWidget);
  });

  testWidgets('Tapping an exam row opens its detail with subjects',
      (tester) async {
    await pumpScreen(tester, const ResultsScreen());

    await tester.tap(find.text('Half Yearly Exam'));
    await tester.pumpAndSettle();

    expect(find.byType(ExamDetailScreen), findsOneWidget);
    expect(find.text('493 of 600 marks · Grade A'), findsOneWidget);
    expect(find.text('Mathematics'), findsOneWidget);
    expect(find.text('88 / 100'), findsOneWidget);
    expect(find.text('Hindi'), findsOneWidget);
    expect(find.text('76 / 100'), findsOneWidget);
  });

  testWidgets(
      'Exams without subject data show an honest note, no invented marks',
      (tester) async {
    await pumpScreen(tester, const ResultsScreen());

    await tester.tap(find.text('Unit Test 2'));
    await tester.pumpAndSettle();

    expect(find.byType(ExamDetailScreen), findsOneWidget);
    expect(find.text('78% · Grade B'), findsOneWidget);
    expect(find.text('Mathematics'), findsNothing);
    expect(
      find.text('Subject-wise marks are not listed for this exam.'),
      findsOneWidget,
    );
  });

  testWidgets('Notifications list shows all five cards with Mark all read',
      (tester) async {
    await pumpScreen(tester, const NotificationsScreen());

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('School updates & alerts'), findsOneWidget);
    expect(find.text('Half Yearly results published'), findsOneWidget);
    expect(find.text('Parent–Teacher Meeting'), findsOneWidget);
    expect(find.text('Fee payment received'), findsOneWidget);
    expect(find.text('Diwali holidays'), findsOneWidget);
    expect(find.text('New homework assigned'), findsOneWidget);
    expect(find.text('Mark all read'), findsOneWidget);
  });

  testWidgets('Tapping a notification opens its detail and marks it read',
      (tester) async {
    await pumpScreen(tester, const NotificationsScreen());

    expect(
      tester
          .widget<Text>(find.text('Half Yearly results published'))
          .style
          ?.fontWeight,
      FontWeight.w700,
    );

    await tester.tap(find.text('Diwali holidays'));
    await tester.pumpAndSettle();

    expect(find.byType(NoticeDetailScreen), findsOneWidget);
    expect(find.byIcon(Icons.celebration_outlined), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Diwali holidays')).style?.fontWeight,
      FontWeight.w600,
    );
    // One unread left, so the action is still offered.
    expect(find.text('Mark all read'), findsOneWidget);
  });

  testWidgets('Mark all read clears the action', (tester) async {
    await pumpScreen(tester, const NotificationsScreen());

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(find.text('Mark all read'), findsNothing);
    expect(
      tester
          .widget<Text>(find.text('Half Yearly results published'))
          .style
          ?.fontWeight,
      FontWeight.w600,
    );
  });

  testWidgets('Notice detail renders standalone, independent of the list',
      (tester) async {
    await pumpScreen(
      tester,
      const NoticeDetailScreen(
        title: 'Annual Sports Day',
        body: 'The Annual Sports Day will be held on Saturday, 13 December.',
        time: '1h ago',
        icon: Icons.emoji_events_outlined,
      ),
    );

    expect(find.text('Annual Sports Day'), findsOneWidget);
    expect(
      find.text(
        'The Annual Sports Day will be held on Saturday, 13 December.',
      ),
      findsOneWidget,
    );
    expect(find.text('1h ago'), findsOneWidget);
    expect(find.byIcon(Icons.emoji_events_outlined), findsOneWidget);
  });
}
