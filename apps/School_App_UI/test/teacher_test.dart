import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_ui/main.dart';

/// Phone-sized test viewport (390x844 logical, 2x DPR), like the
/// reference screenshots. The app opens on the splash screen, which
/// auto-advances to Login; this helper signs in (mock auth — any
/// non-empty values work) and opens the Teacher Portal.
Future<void> pumpTeacherApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const SchoolApp());
  // Splash auto-advances after ~2 s; pumpAndSettle alone does not advance
  // the fake clock far enough for a bare Timer, so pump past it explicitly.
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField).at(0), '9876543210');
  await tester.enterText(find.byType(TextField).at(1), 'password123');
  await tester.tap(find.text('Sign in'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Open Teacher Portal'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Open Teacher Portal'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Role selector offers Teacher Portal and Parent',
      (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const SchoolApp());
    // Splash auto-advances after ~2 s; pumpAndSettle alone does not
    // advance the fake clock far enough for a bare Timer.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Splash auto-advances to the mock login; sign in to reach the
    // role selector.
    await tester.enterText(find.byType(TextField).at(0), '9876543210');
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Choose your view'), findsOneWidget);
    expect(find.text('Teacher Portal'), findsOneWidget);
    expect(find.text('Parent'), findsOneWidget);
    expect(find.text('Open Teacher Portal'), findsOneWidget);
    expect(find.text('Open Parent view'), findsOneWidget);

    await tester.tap(find.text('Open Teacher Portal'));
    await tester.pumpAndSettle();
    expect(find.text('Ms. Sharma'), findsOneWidget);
  });

  testWidgets('Teacher home loads with greeting, stats and quick actions',
      (tester) async {
    await pumpTeacherApp(tester);

    expect(find.text('Teacher Portal'), findsOneWidget);
    expect(find.text('Greenwood Public School'), findsOneWidget);
    expect(find.text('Good Morning,'), findsOneWidget);
    expect(find.text('Ms. Sharma'), findsOneWidget);
    expect(find.text('Class Teacher • VIII-A'), findsOneWidget);
    expect(find.text('42'), findsOneWidget);
    expect(find.text('Students'), findsOneWidget);
    expect(find.text('Pending Tasks'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Timetable'), findsOneWidget);
    expect(find.text('Attendance'), findsOneWidget);
    expect(find.text('Homework'), findsOneWidget);
    expect(find.text('Announcements'), findsOneWidget);
    expect(find.text('Marks'), findsOneWidget);
    expect(find.text("Today's Classes"), findsOneWidget);
    expect(find.text('08:30 – 09:15  •  Class VIII-A'), findsOneWidget);
  });

  testWidgets('Classes tab lists classes and opens Class VIII-A detail',
      (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Classes').last);
    await tester.pumpAndSettle();
    expect(find.text('My Classes'), findsOneWidget);
    expect(find.text('All Classes'), findsOneWidget);
    expect(find.text('Class VIII-A'), findsOneWidget);
    expect(find.text('42 Students'), findsOneWidget);
    expect(find.text('Class VIII-B'), findsOneWidget);
    expect(find.text('Class VII-A'), findsOneWidget);
    expect(find.text('Class VII-B'), findsOneWidget);
    expect(find.text('Manage Classes'), findsOneWidget);

    await tester.tap(find.text('Class VIII-A'));
    await tester.pumpAndSettle();
    expect(find.text('Total Students'), findsOneWidget);
    expect(find.text('Avg. Attendance'), findsOneWidget);
    expect(find.text('96%'), findsOneWidget);
    expect(find.text("Today's Activity"), findsOneWidget);
    expect(find.text('Mathematics'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Chapter 5 – Exercises'), findsOneWidget);
    expect(find.text('Given'), findsOneWidget);
    expect(find.text('Unit Test on Friday'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Manage Classes'), findsOneWidget);
  });

  testWidgets('Timetable shows Monday schedule', (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Timetable'));
    await tester.pumpAndSettle();
    expect(find.text('Nov 24 – Nov 30'), findsOneWidget);
    expect(find.text('Mon'), findsOneWidget);
    expect(find.text('08:30 – 09:15'), findsOneWidget);
    expect(find.text('Mathematics'), findsWidgets);
    expect(find.text('VIII-A'), findsWidgets);
    expect(find.text('Break'), findsOneWidget);
    expect(find.text('Class Meeting'), findsOneWidget);

    // Tuesday has its own timetable now.
    await tester.tap(find.text('Tue'));
    await tester.pumpAndSettle();
    expect(find.text('Science'), findsWidgets);
    expect(find.text('English'), findsWidgets);
  });

  testWidgets('Attendance shows 96% and the history', (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Attendance'));
    await tester.pumpAndSettle();
    expect(find.text('Class VIII-A'), findsOneWidget);
    expect(find.text('Mon, Nov 24'), findsOneWidget);
    expect(find.text('96%'), findsWidgets);
    expect(find.text('Mark Attendance'), findsOneWidget);
    expect(find.text('Attendance History'), findsOneWidget);
    expect(find.text('Nov 21 (Fri)'), findsOneWidget);
    expect(find.text('98%'), findsOneWidget);
    expect(find.text('Nov 18 (Tue)'), findsOneWidget);
    expect(find.text('94%'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Ms. Sharma'), findsOneWidget);
  });

  testWidgets('Homework lists the three assignments', (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Homework'));
    await tester.pumpAndSettle();
    expect(find.text('Assigned'), findsOneWidget);
    expect(find.text('Chapter 5 – Exercises'), findsOneWidget);
    expect(find.text('Practice Set – Algebra'), findsOneWidget);
    expect(find.text('Revision Worksheet'), findsOneWidget);
    expect(find.text('Due: Nov 26'), findsWidgets);
    expect(find.text('Due: Nov 27'), findsOneWidget);
    expect(find.text('Assign Homework'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Ms. Sharma'), findsOneWidget);
  });

  testWidgets('Marks shows the five subject averages', (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Marks'));
    await tester.pumpAndSettle();
    expect(find.text('Marks & Results'), findsOneWidget);
    expect(find.text('Unit Test 1'), findsOneWidget);
    expect(find.text('Mathematics'), findsOneWidget);
    expect(find.text('82%'), findsOneWidget);
    expect(find.text('Science'), findsOneWidget);
    expect(find.text('78%'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('88%'), findsOneWidget);
    expect(find.text('Social Science'), findsOneWidget);
    expect(find.text('76%'), findsOneWidget);
    expect(find.text('Computer'), findsOneWidget);
    expect(find.text('92%'), findsOneWidget);
    expect(find.text('Enter Marks'), findsOneWidget);
    expect(find.text('Generate Report'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Ms. Sharma'), findsOneWidget);
  });

  testWidgets('Communication tab lists message threads', (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Communication'));
    await tester.pumpAndSettle();
    expect(find.text('Class VIII-A (42)'), findsOneWidget);
    expect(find.text('Riya Mehta'), findsOneWidget);
    expect(find.text('Parent – Aarav S.'), findsOneWidget);
    expect(find.text('Teaching Staff'), findsOneWidget);
    expect(find.text('10:24 AM'), findsOneWidget);

    await tester.tap(find.text('Riya Mehta'));
    await tester.pumpAndSettle();
    expect(find.textContaining('can I submit'), findsWidgets);
  });

  testWidgets('Announcements lists the three published notices',
      (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Announcements'));
    await tester.pumpAndSettle();
    expect(find.text('Published'), findsOneWidget);
    expect(find.text('Unit Test on Friday'), findsOneWidget);
    expect(find.text('Science Exhibition'), findsOneWidget);
    expect(find.text('PTM – 30 Nov'), findsOneWidget);
    expect(find.text('New Announcement'), findsOneWidget);

    await tester.tap(find.text('Drafts'));
    await tester.pumpAndSettle();
    expect(find.text('PTM Reminder'), findsOneWidget);
    expect(find.text('Winter Uniform Notice'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Ms. Sharma'), findsOneWidget);
  });

  testWidgets('Academics hub links the four academic screens',
      (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Academics'));
    await tester.pumpAndSettle();
    expect(find.text('Ms. Sharma • Class VIII-A'), findsOneWidget);
    expect(find.text('Timetable'), findsOneWidget);
    expect(find.text('Attendance'), findsOneWidget);
    expect(find.text('Homework'), findsOneWidget);
    expect(find.text('Marks & Results'), findsOneWidget);

    await tester.tap(find.text('Timetable'));
    await tester.pumpAndSettle();
    expect(find.text('Nov 24 – Nov 30'), findsOneWidget);
  });

  testWidgets('More tab lists rows and switches to Parent view',
      (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('Lesson Plans'), findsOneWidget);
    expect(find.text('Study Material'), findsOneWidget);
    expect(find.text('Leave & Requests'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Reports'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Switch to Parent view'), findsOneWidget);

    await tester.ensureVisible(find.text('Switch to Parent view'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Switch to Parent view'));
    await tester.pumpAndSettle();
    expect(find.text('Choose your view'), findsOneWidget);
  });

  testWidgets('Swap button on teacher home returns to role selector',
      (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.byIcon(Icons.swap_horiz));
    await tester.pumpAndSettle();
    expect(find.text('Choose your view'), findsOneWidget);

    await tester.ensureVisible(find.text('Open Parent view'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open Parent view'));
    await tester.pumpAndSettle();
    expect(find.text('Mrs. Singh'), findsOneWidget);
  });

  testWidgets('Class detail Students tab lists all 42 students',
      (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Classes').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Class VIII-A'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Students'));
    await tester.pumpAndSettle();
    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.text('Riya Mehta'), findsOneWidget);
    expect(find.text('Myra Kapoor'), findsOneWidget);
    expect(find.textContaining('Roll No. 42'), findsOneWidget);
    expect(find.textContaining('Roll No. 12'), findsOneWidget);
  });

  testWidgets('All Classes lists eight classes', (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Classes').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('All Classes'));
    await tester.pumpAndSettle();
    expect(find.text('Class VI-A'), findsOneWidget);
    expect(find.text('Class VI-B'), findsOneWidget);
    expect(find.text('Class IX-A'), findsOneWidget);
    expect(find.text('Class IX-B'), findsOneWidget);
  });

  testWidgets('Mark Attendance opens the roster and saves', (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Attendance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark Attendance'));
    await tester.pumpAndSettle();
    expect(find.text('Class VIII-A • Mon, Nov 24'), findsOneWidget);
    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.text('Myra Kapoor'), findsOneWidget);
    expect(find.text('Save Attendance'), findsOneWidget);

    await tester.ensureVisible(find.text('Save Attendance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Attendance'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Attendance saved'), findsOneWidget);
  });

  testWidgets('Attendance class chip switches the class', (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Attendance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Class VIII-A'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Class VIII-B'));
    await tester.pumpAndSettle();
    expect(find.text('95%'), findsWidgets);
    expect(find.text('38'), findsOneWidget);
  });

  testWidgets('Attendance history View All lists ten days', (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Attendance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View All >'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Last 10 school days'), findsOneWidget);
    expect(find.text('Nov 10 (Mon)'), findsOneWidget);
    expect(find.text('Nov 14 (Fri)'), findsOneWidget);
  });

  testWidgets('Homework Completed tab lists submitted work', (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Homework'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    expect(find.text('Chapter 4 – Exercises'), findsOneWidget);
    expect(find.text('Worksheet – Fractions'), findsOneWidget);
    expect(find.text('Submitted Nov 20'), findsOneWidget);
  });

  testWidgets('Assign Homework adds a new item', (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Homework'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Assign Homework'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Assign Homework'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).first,
      'Chapter 6 – Reading',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Chapter 6 – Reading'), findsOneWidget);
  });

  testWidgets('Enter Marks shows the roster and saves', (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Marks'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enter Marks'));
    await tester.pumpAndSettle();
    expect(find.text('Unit Test 1 • Mathematics'), findsOneWidget);
    expect(find.textContaining('Class average: 82%'), findsOneWidget);
    expect(find.text('Save Marks'), findsOneWidget);

    await tester.ensureVisible(find.text('Save Marks'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Marks'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Marks saved'), findsOneWidget);
  });

  testWidgets('Generate Report shows the class report', (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Marks'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Generate Report'));
    await tester.pumpAndSettle();
    expect(find.text('Class Report'), findsOneWidget);
    expect(find.text('Overall Average'), findsOneWidget);
    expect(find.text('83%'), findsOneWidget);
    expect(find.text('Grade distribution'), findsOneWidget);
    expect(find.textContaining('Tanvi Reddy'), findsOneWidget);
  });

  testWidgets('Lesson Plans lists weekly plans', (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Lesson Plans'));
    await tester.pumpAndSettle();
    expect(find.text('Week 1 • Nov 24 – 28'), findsOneWidget);
    expect(find.text('Algebra – Linear Equations'), findsOneWidget);
    expect(find.text('Light – Reflection'), findsOneWidget);
    expect(find.text('Week 2 • Dec 1 – 5'), findsOneWidget);
    expect(find.text('Add Lesson Plan'), findsOneWidget);
  });

  testWidgets('Study Material lists files by subject', (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Study Material'));
    await tester.pumpAndSettle();
    expect(find.text('Mathematics'), findsOneWidget);
    expect(find.text('Algebra notes (PDF)'), findsOneWidget);
    expect(find.text('Light chapter slides (PPT)'), findsOneWidget);
    expect(find.text('Grammar worksheet (PDF)'), findsOneWidget);
  });

  testWidgets('Manage Classes adds a class', (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Classes').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Manage Classes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Manage Classes'));
    await tester.pumpAndSettle();
    expect(find.text('Add Class'), findsOneWidget);
    await tester.tap(find.text('Add Class'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Class VI-C');
    await tester.enterText(find.byType(TextField).at(1), '35');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Class VI-C'), findsOneWidget);
    expect(find.text('35 Students'), findsOneWidget);
  });

  testWidgets('Compose sends a new message', (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Communication'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Diya Verma');
    await tester.enterText(
      find.byType(TextField).at(1),
      'Hello, can we talk?',
    );
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Diya Verma'), findsOneWidget);
    expect(find.text('Hello, can we talk?'), findsOneWidget);
  });

  testWidgets('New Announcement publishes to the list', (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Announcements'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('New Announcement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New Announcement'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Sports Day');
    await tester.enterText(
      find.byType(TextField).at(1),
      'Sports Day is on 5 Dec.',
    );
    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();
    expect(find.text('Sports Day'), findsOneWidget);
  });

  testWidgets('Draft announcements can be published', (tester) async {
    await pumpTeacherApp(tester);

    await tester.tap(find.text('Announcements'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Drafts'));
    await tester.pumpAndSettle();
    expect(find.text('PTM Reminder'), findsOneWidget);
    await tester.tap(find.text('Publish').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Published'));
    await tester.pumpAndSettle();
    expect(find.text('PTM Reminder'), findsOneWidget);
  });
}
