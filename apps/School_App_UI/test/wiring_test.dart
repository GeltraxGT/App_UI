import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_ui/main.dart';

/// Wiring tests: every row, tile and button that used to open the
/// generic SimpleDetailScreen (or a "not part of this sample" SnackBar)
/// must now open its real screen. These tests assert the navigation,
/// not the screens' internals (those have their own test files).

Future<void> _pumpParent(WidgetTester tester) async {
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
  await tester.ensureVisible(find.text('Open Parent view'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Open Parent view'));
  await tester.pumpAndSettle();
}

Future<void> _pumpTeacher(WidgetTester tester) async {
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
  await tester.tap(find.text('Open Teacher Portal'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Home Homework quick action opens HomeworkScreen',
      (tester) async {
    await _pumpParent(tester);

    await tester.tap(find.text('Homework').first);
    await tester.pumpAndSettle();
    expect(find.text('Algebra: Linear equations'), findsOneWidget);
  });

  testWidgets('Fees Pay Now opens the mock payment sheet', (tester) async {
    await _pumpParent(tester);

    await tester.tap(find.text('Fees'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pay Now'));
    await tester.pumpAndSettle();
    expect(find.text('Demo payment — no real money moves.'), findsOneWidget);

    await tester.tap(find.textContaining('Pay ₹'));
    await tester.pumpAndSettle();
    expect(
      find.text('Payment of ₹8,500 successful (demo)'),
      findsOneWidget,
    );
  });

  testWidgets('Fees Fee Summary row opens FeeSummaryScreen', (tester) async {
    await _pumpParent(tester);

    await tester.tap(find.text('Fees'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fee Summary'));
    await tester.pumpAndSettle();
    // The summary shows the paid/due tiles and the Invoices section;
    // the receipt numbers themselves live on the detail screens.
    expect(find.text('Invoices'), findsOneWidget);
    expect(find.text('₹42,000'), findsWidgets);
  });

  testWidgets('Announcements row opens NoticeDetailScreen', (tester) async {
    await _pumpParent(tester);

    await tester.ensureVisible(find.text('Circulars'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Circulars'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PTM Notice'));
    await tester.pumpAndSettle();
    expect(find.text('PTM Notice'), findsWidgets);
  });

  testWidgets('School tab Transport tile opens TransportScreen',
      (tester) async {
    await _pumpParent(tester);

    await tester.tap(find.text('School'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transport'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Route 1'), findsWidgets);
  });

  testWidgets('Profile App Settings opens ChangePasswordScreen',
      (tester) async {
    await _pumpParent(tester);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('App Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();
    expect(find.text('Set a new password'), findsOneWidget);
  });

  testWidgets('Profile Help & Support opens HelpDeskScreen', (tester) async {
    await _pumpParent(tester);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Help & Support'));
    await tester.pumpAndSettle();
    expect(find.text('Raise & track tickets'), findsOneWidget);
  });

  testWidgets('Teacher Fee Collection quick action opens FeeCollectionScreen',
      (tester) async {
    await _pumpTeacher(tester);

    await tester.ensureVisible(find.text('Fee Collection'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fee Collection'));
    await tester.pumpAndSettle();
    expect(find.text('₹1,20,000'), findsOneWidget);
  });

  testWidgets('Teacher Capture Photos quick action opens CapturePhotosScreen',
      (tester) async {
    await _pumpTeacher(tester);

    await tester.ensureVisible(find.text('Capture Photos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Capture Photos'));
    await tester.pumpAndSettle();
    expect(
      find.text('Demo — photos are simulated, no camera is used.'),
      findsOneWidget,
    );
  });

  testWidgets('Teacher Profile sign out returns to Login', (tester) async {
    await _pumpTeacher(tester);

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Ms. Sharma'), findsWidgets);

    await tester.ensureVisible(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out?'), findsOneWidget);

    // The dialog button is the second 'Sign out' in the tree.
    await tester.tap(find.text('Sign out').last);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Teacher More Leave & Requests opens TeacherLeaveScreen',
      (tester) async {
    await _pumpTeacher(tester);

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Leave & Requests'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave & Requests'));
    await tester.pumpAndSettle();
    expect(find.text('Apply for leave'), findsOneWidget);
  });

  testWidgets('Teacher Study Material file opens TeacherFileDetailScreen',
      (tester) async {
    await _pumpTeacher(tester);

    await tester.ensureVisible(find.text('Study Material'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Study Material'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Algebra notes (PDF)'));
    await tester.pumpAndSettle();
    expect(find.text('Open file (demo)'), findsOneWidget);
  });
}
