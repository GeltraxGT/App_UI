import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_ui/screens/parent_academics_extra.dart';
import 'package:school_app_ui/screens/parent_profile.dart';
import 'package:school_app_ui/screens/parent_services.dart';

/// Phone-sized test viewport (390x844 logical, 2x DPR), like
/// test/school_test.dart.
Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(home: screen));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Events screen lists events and Register toggles', (
    tester,
  ) async {
    await pumpScreen(tester, const EventsScreen());

    expect(find.text('Annual Day'), findsOneWidget);
    expect(find.text('12 Dec 2026 • Main hall'), findsOneWidget);
    expect(find.text('Sports Day'), findsOneWidget);
    expect(find.text('Science Exhibition'), findsOneWidget);
    expect(find.text('Register'), findsNWidgets(3));

    await tester.tap(find.text('Register').first);
    await tester.pumpAndSettle();
    expect(find.text('Registered ✓'), findsOneWidget);
    expect(find.text('Register'), findsNWidgets(2));
  });

  testWidgets(
    'Transport screen lists routes and live location shows a SnackBar',
    (tester) async {
      await pumpScreen(tester, const TransportScreen());

      expect(find.text('Route 1 — Green Park'), findsOneWidget);
      expect(find.text('Pickup 7:10 AM • Bus 12'), findsOneWidget);
      expect(find.text('Route 2 — Lake Town'), findsOneWidget);
      expect(find.text('Route 3 — Old City'), findsOneWidget);
      expect(find.text('Live location (demo)'), findsOneWidget);

      await tester.tap(find.text('Track'));
      await tester.pump();
      expect(
        find.text('Bus is at Green Park, 10 min away (demo)'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Library screen shows overdue pill and Renew extends the due date',
    (tester) async {
      await pumpScreen(tester, const LibraryScreen());

      expect(find.text('Wings of Fire'), findsOneWidget);
      expect(find.text('Overdue'), findsOneWidget);
      expect(find.text('Malgudi Days'), findsOneWidget);
      expect(find.text('Charlotte’s Web'), findsOneWidget);

      await tester.tap(find.text('Renew').first);
      await tester.pump();
      expect(find.text('Renewed till 15 Dec 2026'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.textContaining('Due 15 Dec 2026'), findsOneWidget);
    },
  );

  testWidgets('Health screen reports an illness to the nurse', (tester) async {
    await pumpScreen(tester, const HealthScreen());

    expect(find.text('Annual health checkup'), findsOneWidget);
    expect(find.text('12 Oct 2026 • Normal'), findsOneWidget);
    expect(find.text('Next checkup'), findsOneWidget);
    expect(find.text('Jan 2027 • Annual health checkup'), findsOneWidget);

    await tester.tap(find.text('Report an illness'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), 'Fever and cough');
    await tester.tap(find.text('Submit report'));
    await tester.pump();
    expect(find.text('Reported to the school nurse (demo)'), findsOneWidget);
  });

  testWidgets('Certificates screen Apply marks a certificate Requested', (
    tester,
  ) async {
    await pumpScreen(tester, const CertificatesScreen());

    expect(find.text('Bonafide certificate'), findsOneWidget);
    expect(find.text('Transfer Certificate'), findsOneWidget);
    expect(find.text('ID card'), findsOneWidget);
    expect(find.text('Available'), findsNWidgets(2));
    expect(find.text('Apply'), findsOneWidget);

    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Admission to a new school');
    await tester.tap(find.text('Submit request'));
    await tester.pumpAndSettle();
    expect(find.text('Requested'), findsOneWidget);
    expect(find.text('Apply'), findsNothing);
  });

  testWidgets('Leave screen submit adds a Pending request', (tester) async {
    await pumpScreen(tester, const LeaveRequestScreen());

    expect(find.text('Your requests'), findsOneWidget);
    expect(find.text('Sick leave — 18 Nov'), findsOneWidget);
    expect(find.text('Family function — 2 Dec'), findsOneWidget);
    expect(find.text('07 Dec 2026'), findsOneWidget);
    expect(find.text('08 Dec 2026'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(2), 'Family function');
    await tester.tap(find.text('Submit request'));
    await tester.pumpAndSettle();
    expect(
      find.text('Family function — 07 Dec 2026 to 08 Dec 2026'),
      findsOneWidget,
    );
    expect(find.text('Pending'), findsNWidgets(2));
  });

  testWidgets('Gallery screen shows albums and tapping shows a SnackBar', (
    tester,
  ) async {
    await pumpScreen(tester, const GalleryScreen());

    expect(find.text('Annual Day'), findsOneWidget);
    expect(find.text('Sports Day'), findsOneWidget);
    expect(find.text('Diwali'), findsOneWidget);
    expect(find.text('Science Fair'), findsOneWidget);
    expect(find.text('Picnic'), findsOneWidget);
    expect(find.text('Classroom'), findsOneWidget);

    await tester.tap(find.text('Annual Day'));
    await tester.pump();
    expect(find.text('12 photos (demo)'), findsOneWidget);
  });

  testWidgets('Feedback screen rejects an empty message and sends a real one', (
    tester,
  ) async {
    await pumpScreen(tester, const FeedbackScreen());

    expect(find.text('Teaching'), findsOneWidget);
    expect(find.text('Transport'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Other'), findsOneWidget);

    await tester.tap(find.text('Send feedback'));
    await tester.pumpAndSettle();
    expect(find.text('Please write your feedback'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Great teaching this term');
    await tester.tap(find.text('Send feedback'));
    await tester.pump();
    expect(
      find.text('Thank you! Your feedback was sent (demo)'),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
    expect(find.text('Great teaching this term'), findsNothing);
  });

  testWidgets('My Children screen lists both children and Switch works', (
    tester,
  ) async {
    await pumpScreen(tester, const MyChildrenScreen());

    expect(find.text('Riya Singh'), findsOneWidget);
    expect(find.text('Class 8 • Section A'), findsOneWidget);
    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.text('Class 5 • Section B'), findsOneWidget);
    expect(find.text('Current'), findsOneWidget);

    await tester.tap(find.text('Switch child'));
    await tester.pump();
    expect(find.text('Switched to Aarav (demo)'), findsOneWidget);
  });

  testWidgets('Documents screen lists documents and Download saves', (
    tester,
  ) async {
    await pumpScreen(tester, const DocumentsScreen());

    expect(find.text('ID card'), findsOneWidget);
    expect(find.text('Fee receipts'), findsOneWidget);
    expect(find.text('Bonafide certificate'), findsOneWidget);
    expect(find.text('Report card'), findsOneWidget);

    await tester.tap(find.text('Download').first);
    await tester.pump();
    expect(find.text('Saved (demo)'), findsOneWidget);
  });

  testWidgets('App Settings rows work and Change password calls back', (
    tester,
  ) async {
    var changePasswordCalled = false;
    var helpDeskCalled = false;
    await pumpScreen(
      tester,
      AppSettingsScreen(
        onChangePassword: () => changePasswordCalled = true,
        onHelpDesk: () => helpDeskCalled = true,
      ),
    );

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.byType(Switch), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('Privacy'), findsOneWidget);
    expect(find.text('Change password'), findsOneWidget);
    expect(find.text('Help & Support'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();
    expect(changePasswordCalled, isTrue);
    expect(helpDeskCalled, isFalse);

    await tester.tap(find.text('Help & Support'));
    await tester.pumpAndSettle();
    expect(helpDeskCalled, isTrue);
  });

  testWidgets('Study Material opens a file detail screen', (tester) async {
    await pumpScreen(tester, const ParentStudyMaterialScreen());

    expect(find.text('Mathematics'), findsOneWidget);
    expect(find.text('Algebra notes'), findsOneWidget);
    expect(find.text('Solar System notes'), findsOneWidget);
    expect(find.text('Grammar workbook'), findsOneWidget);

    await tester.tap(find.text('Algebra notes'));
    await tester.pumpAndSettle();
    expect(find.text('Open PDF (demo)'), findsOneWidget);

    await tester.tap(find.text('Open PDF (demo)'));
    await tester.pump();
    expect(find.text('Opening PDF (demo)'), findsOneWidget);
  });

  testWidgets('Syllabus expands a subject to show chapters', (tester) async {
    await pumpScreen(tester, const SyllabusScreen());

    expect(find.text('Mathematics'), findsOneWidget);
    expect(find.text('Science'), findsOneWidget);
    expect(find.text('Social Science'), findsOneWidget);
    expect(find.text('Computer'), findsOneWidget);
    expect(find.text('Linear equations'), findsNothing);

    await tester.tap(find.text('Mathematics'));
    await tester.pumpAndSettle();
    expect(find.text('Linear equations'), findsOneWidget);
    expect(find.text('Algebra'), findsOneWidget);
    expect(find.text('Geometry'), findsOneWidget);
  });

  testWidgets('Progress Report shows 82 percent, subjects and attendance', (
    tester,
  ) async {
    await pumpScreen(tester, const ProgressReportScreen());

    expect(find.text('82%'), findsOneWidget);
    expect(find.text('493 of 600 marks • Grade A'), findsOneWidget);
    expect(find.text('Mathematics'), findsOneWidget);
    expect(find.text('88 / 100'), findsOneWidget);
    expect(find.text('Science'), findsOneWidget);
    expect(find.text('85 / 100'), findsOneWidget);
    expect(find.text('Hindi'), findsOneWidget);
    expect(find.text('76 / 100'), findsOneWidget);
    expect(find.text('Attendance this term: 94%'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Download report (demo)'),
      200,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Download report (demo)'));
    await tester.pump();
    expect(find.text('Report saved (demo)'), findsOneWidget);
  });
}
