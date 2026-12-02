import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_ui/screens/teacher_fees_photos.dart';
import 'package:school_app_ui/screens/teacher_more_extra.dart';
import 'package:school_app_ui/shared.dart';

/// Phone-sized test viewport (390x844 logical, 2x DPR), like
/// test/school_test.dart. Screens are pumped directly in a MaterialApp.
Future<void> pumpNewScreen(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.paper,
        colorScheme: const ColorScheme.light(
          primary: AppColors.sageDark,
          surface: AppColors.card,
          onSurface: AppColors.ink,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.paper,
          foregroundColor: AppColors.ink,
          elevation: 0,
        ),
      ),
      home: screen,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Fee collection (T-07)', () {
    testWidgets('renders summary tiles and the Figma seed rows',
        (tester) async {
      await pumpNewScreen(tester, const FeeCollectionScreen());

      expect(find.text('Fee collection'), findsOneWidget);
      expect(find.text('Class VIII-A · November'), findsOneWidget);
      expect(find.text('Collected'), findsOneWidget);
      expect(find.text('₹1,20,000'), findsOneWidget);
      expect(find.text('Pending'), findsWidgets);
      expect(find.text('₹45,000'), findsOneWidget);
      expect(find.text('VIII-A'), findsOneWidget);
      expect(find.text('VIII-B'), findsOneWidget);
      // Seed pattern over 42 students: 17 Paid, 17 Pending, 8 No record.
      expect(find.text('Paid'), findsNWidgets(17));
      expect(find.text('No record'), findsNWidgets(8));
      expect(find.text('Record'), findsNWidgets(17));
      expect(find.text('Kabir Singh'), findsOneWidget);
      expect(find.text('Ananya Patel'), findsOneWidget);
      expect(find.text('Class VIII-A · ₹2,500 due'), findsWidgets);
      expect(find.text('Class VIII-A · ₹1,000 due'), findsWidgets);
    });

    testWidgets('Record payment marks a Pending row Paid', (tester) async {
      await pumpNewScreen(tester, const FeeCollectionScreen());

      // First Record button is Ananya Patel's (roster order: Kabir is
      // Paid, Ananya is the first Pending row).
      await tester.tap(find.text('Record').first);
      await tester.pumpAndSettle();
      expect(find.text('Record payment'), findsOneWidget);
      expect(find.text('Ananya Patel · Class VIII-A'), findsOneWidget);
      expect(find.text('2500'), findsOneWidget);
      expect(find.text('UPI'), findsOneWidget);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Payment recorded.'), findsOneWidget);
      expect(find.text('Record'), findsNWidgets(16));
      expect(find.text('Paid'), findsNWidgets(18));
    });

    testWidgets('Record payment rejects an empty amount', (tester) async {
      await pumpNewScreen(tester, const FeeCollectionScreen());

      await tester.tap(find.text('Record').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Enter an amount greater than 0.'), findsOneWidget);
      expect(find.text('Record payment'), findsOneWidget);
    });

    testWidgets('class chips re-seed the list from TeacherData',
        (tester) async {
      await pumpNewScreen(tester, const FeeCollectionScreen());

      await tester.tap(find.text('VIII-B'));
      await tester.pumpAndSettle();
      expect(find.text('Class VIII-B · November'), findsOneWidget);
      // VIII-B has 40 students: 16 Paid, 16 Pending, 8 No record.
      expect(find.text('Record'), findsNWidgets(16));
      expect(find.text('Paid'), findsNWidgets(16));
    });
  });

  group('Capture photos (T-08)', () {
    testWidgets('renders the status list and the demo note',
        (tester) async {
      await pumpNewScreen(tester, const CapturePhotosScreen());

      expect(find.text('Capture photos'), findsOneWidget);
      expect(find.text('Student ID photos'), findsOneWidget);
      expect(
        find.text('Demo — photos are simulated, no camera is used.'),
        findsOneWidget,
      );
      expect(find.text('9 of 42 uploaded'), findsOneWidget);
      // Seed pattern over 42 students: 9 Uploaded, 17 Pending,
      // 8 Uploading, 8 Failed.
      expect(find.text('Uploaded'), findsNWidgets(9));
      expect(find.text('Pending'), findsNWidgets(17));
      expect(find.text('Uploading'), findsNWidgets(8));
      expect(find.text('Failed'), findsNWidgets(8));
      expect(find.text('Capture'), findsNWidgets(17));
      expect(find.text('Retake'), findsNWidgets(17));
      expect(find.text('Roll 1 · VIII-A'), findsOneWidget);
    });

    testWidgets('Capture moves a Pending row to Uploaded', (tester) async {
      await pumpNewScreen(tester, const CapturePhotosScreen());

      // First Capture button is Ananya Patel's (roster order: Kabir is
      // Uploaded, Ananya is the first Pending row).
      await tester.tap(find.text('Capture').first);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Uploading'), findsNWidgets(9));

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Uploading'), findsNothing);
      expect(find.text('Photo uploaded for Ananya Patel.'), findsOneWidget);
      expect(find.text('Capture'), findsNWidgets(16));
      expect(find.text('Retake'), findsNWidgets(26));
      expect(find.text('18 of 42 uploaded'), findsOneWidget);
    });

    testWidgets('Retake on an Uploaded row re-uploads it', (tester) async {
      await pumpNewScreen(tester, const CapturePhotosScreen());

      // First Retake button is Kabir Singh's (Uploaded row).
      await tester.tap(find.text('Retake').first);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Uploading'), findsNWidgets(9));

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Uploading'), findsNothing);
      expect(find.text('Photo uploaded for Kabir Singh.'), findsOneWidget);
      expect(find.text('Capture'), findsNWidgets(17));
      // Kabir returns to Uploaded, so Retake is 17 + the 8 completed
      // initial uploads = 25.
      expect(find.text('Retake'), findsNWidgets(25));
    });

    testWidgets('Retake on a Failed row retries the upload',
        (tester) async {
      await pumpNewScreen(tester, const CapturePhotosScreen());

      // Retake buttons in tree order: Kabir (Uploaded) first, then
      // Aarav Sharma (Failed).
      await tester.tap(find.text('Retake').at(1));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Photo uploaded for Aarav Sharma.'), findsOneWidget);
      expect(find.text('Failed'), findsNWidgets(7));
    });
  });

  group('Teacher profile (T-10)', () {
    testWidgets('renders the hero and details without an Email row',
        (tester) async {
      await pumpNewScreen(
        tester,
        TeacherProfileScreen(onSignOut: () {}),
      );

      expect(find.text('MS'), findsOneWidget);
      expect(find.text('Ms. Sharma'), findsNWidgets(2));
      expect(find.text('Class Teacher · VIII-A'), findsOneWidget);
      expect(find.text('Greenwood High'), findsOneWidget);
      expect(find.text('+91 98765 43210'), findsOneWidget);
      expect(find.text('Mathematics, Science'), findsOneWidget);
      expect(find.text('VIII-A, VIII-B, VII-A, VII-B'), findsOneWidget);
      expect(find.text('Email'), findsNothing);
      expect(find.text('Sign out'), findsOneWidget);
    });

    testWidgets('Sign out asks for confirmation, then calls onSignOut',
        (tester) async {
      var signedOut = false;
      await pumpNewScreen(
        tester,
        TeacherProfileScreen(onSignOut: () => signedOut = true),
      );

      await tester.tap(find.text('Sign out').first);
      await tester.pumpAndSettle();
      expect(find.text('Sign out?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(signedOut, isFalse);
      expect(find.text('Sign out?'), findsNothing);

      await tester.tap(find.text('Sign out').first);
      await tester.pumpAndSettle();
      // The dialog action is the last 'Sign out' in the tree.
      await tester.tap(find.text('Sign out').last);
      await tester.pumpAndSettle();
      expect(signedOut, isTrue);
    });
  });

  group('Leave & Requests', () {
    testWidgets('submitting adds a Pending request to the list',
        (tester) async {
      await pumpNewScreen(tester, const TeacherLeaveScreen());

      expect(find.text('Leave & Requests'), findsOneWidget);
      expect(find.text('12 days left'), findsOneWidget);
      expect(find.text('Personal'), findsOneWidget);
      expect(find.text('Sick'), findsOneWidget);
      expect(find.text('Approved'), findsNWidgets(2));
      expect(find.text('Apply for leave'), findsOneWidget);

      await tester.tap(find.byKey(const Key('leaveFrom')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('leaveTo')));
      await tester.pumpAndSettle();
      // Pick a different day so the request shows a date range.
      await tester.tap(find.text('26'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('leaveReason')),
        'Family function',
      );
      await tester.tap(find.text('Submit request'));
      await tester.pumpAndSettle();

      expect(find.text('Leave request submitted.'), findsOneWidget);
      expect(find.text('Family function'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(
        find.text('24 Nov 2026 – 26 Nov 2026'),
        findsOneWidget,
      );
    });
  });

  group('Calendar', () {
    testWidgets('lists November events and expands one on tap',
        (tester) async {
      await pumpNewScreen(tester, const TeacherCalendarScreen());

      expect(find.text('Calendar'), findsOneWidget);
      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('PTM'), findsOneWidget);
      expect(find.text('Science Exhibition'), findsOneWidget);
      expect(find.text('Unit Test'), findsOneWidget);
      expect(find.text('Diwali break'), findsOneWidget);
      expect(find.text('Sun, 30 Nov 2026'), findsOneWidget);
      expect(
        find.text('Parent-teacher meeting for all classes.'),
        findsNothing,
      );

      await tester.tap(find.text('PTM'));
      await tester.pumpAndSettle();
      expect(
        find.text('Parent-teacher meeting for all classes.'),
        findsOneWidget,
      );
    });
  });

  group('Settings', () {
    testWidgets('switches toggle and info rows show a demo SnackBar',
        (tester) async {
      await pumpNewScreen(tester, const TeacherSettingsScreen());

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Sound'), findsOneWidget);
      expect(find.text('Dark mode'), findsOneWidget);
      expect(find.byType(Switch), findsNWidgets(3));

      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      final switches = tester
          .widgetList<Switch>(find.byType(Switch))
          .toList();
      expect(switches.first.value, isFalse);

      await tester.tap(find.text('About'));
      await tester.pumpAndSettle();
      expect(find.text('Demo'), findsOneWidget);

      await tester.tap(find.text('Privacy policy'));
      await tester.pumpAndSettle();
      expect(find.text('Demo'), findsOneWidget);
    });
  });

  group('Study-material file detail', () {
    testWidgets('renders the file and the demo open button',
        (tester) async {
      await pumpNewScreen(
        tester,
        const TeacherFileDetailScreen(
          title: 'Algebra notes (PDF)',
          subtitle: '2.1 MB • Nov 20',
        ),
      );

      expect(find.text('Algebra notes (PDF)'), findsOneWidget);
      expect(find.text('2.1 MB • Nov 20'), findsOneWidget);
      expect(find.text('Open file (demo)'), findsOneWidget);

      await tester.tap(find.text('Open file (demo)'));
      await tester.pumpAndSettle();
      expect(
        find.text('Demo — file preview not available.'),
        findsOneWidget,
      );
    });
  });
}
