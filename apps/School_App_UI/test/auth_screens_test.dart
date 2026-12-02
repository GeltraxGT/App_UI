import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_ui/screens/auth_screens.dart';

/// Phone-sized test viewport (390x844 logical, 2x DPR), like
/// test/school_test.dart. Each screen is pumped on its own — no
/// navigation beyond the screen under test.
Future<void> pumpAuthScreen(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(home: screen));
  await tester.pumpAndSettle();
}

void main() {
  group('SplashScreen', () {
    testWidgets('renders logo, tagline and footer', (tester) async {
      var finished = false;
      await pumpAuthScreen(
        tester,
        SplashScreen(onFinished: () => finished = true),
      );

      expect(find.text('S'), findsOneWidget);
      expect(find.text('Simpedu'), findsOneWidget);
      expect(
        find.text('Attendance, homework and fees — in one place.'),
        findsOneWidget,
      );
      expect(
        find.text('Greenwood High  ·  Parent & Teacher app'),
        findsOneWidget,
      );
      expect(finished, isFalse);
    });

    testWidgets('calls onFinished after ~2 seconds', (tester) async {
      var finished = false;
      await pumpAuthScreen(
        tester,
        SplashScreen(onFinished: () => finished = true),
      );

      await tester.pump(const Duration(seconds: 2));
      expect(finished, isTrue);
    });
  });

  group('LoginScreen', () {
    testWidgets('renders header, role picker, fields and demo hint',
        (tester) async {
      await pumpAuthScreen(
        tester,
        LoginScreen(onSignedIn: (_) {}, onForgotPassword: () {}),
      );

      expect(find.text('Simpedu'), findsOneWidget);
      expect(find.text('Greenwood High'), findsOneWidget);
      expect(find.text('Welcome back'), findsOneWidget);
      expect(
        find.text("Sign in to see your child's school day."),
        findsOneWidget,
      );
      expect(find.text('Parent'), findsOneWidget);
      expect(find.text('Teacher'), findsOneWidget);
      expect(find.text('Phone number'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Forgot password?'), findsOneWidget);
      expect(
        find.text('Demo mode — any phone number and password works.'),
        findsOneWidget,
      );
    });

    testWidgets('empty fields show inline errors on sign-in', (tester) async {
      await pumpAuthScreen(
        tester,
        LoginScreen(onSignedIn: (_) {}, onForgotPassword: () {}),
      );

      await tester.ensureVisible(find.text('Sign in'));
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Enter your phone number'), findsOneWidget);
      expect(find.text('Enter your password'), findsOneWidget);
    });

    testWidgets('filled fields sign in with the picked role (Parent default)',
        (tester) async {
      String? signedInRole;
      await pumpAuthScreen(
        tester,
        LoginScreen(
          onSignedIn: (role) => signedInRole = role,
          onForgotPassword: () {},
        ),
      );

      await tester.enterText(
        find.byType(TextFormField).at(0),
        '9876543210',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
      await tester.ensureVisible(find.text('Sign in'));
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(signedInRole, 'Parent');
      expect(find.text('Enter your phone number'), findsNothing);
      expect(find.text('Enter your password'), findsNothing);
    });

    testWidgets('picking Teacher signs in with Teacher', (tester) async {
      String? signedInRole;
      await pumpAuthScreen(
        tester,
        LoginScreen(
          onSignedIn: (role) => signedInRole = role,
          onForgotPassword: () {},
        ),
      );

      await tester.tap(find.text('Teacher'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).at(0),
        '9876543210',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
      await tester.ensureVisible(find.text('Sign in'));
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(signedInRole, 'Teacher');
    });

    testWidgets('forgot password calls onForgotPassword', (tester) async {
      var forgot = false;
      await pumpAuthScreen(
        tester,
        LoginScreen(
          onSignedIn: (_) {},
          onForgotPassword: () => forgot = true,
        ),
      );

      await tester.ensureVisible(find.text('Forgot password?'));
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();

      expect(forgot, isTrue);
    });
  });

  group('ChangePasswordScreen', () {
    testWidgets('renders title, subtitle, fields and hint', (tester) async {
      await pumpAuthScreen(
        tester,
        ChangePasswordScreen(onUpdated: () {}),
      );

      expect(find.text('Set a new password'), findsOneWidget);
      expect(
        find.text(
          'Your account was created with a default password. Choose a new one to continue.',
        ),
        findsOneWidget,
      );
      expect(find.text('New password'), findsOneWidget);
      expect(find.text('Confirm new password'), findsOneWidget);
      expect(find.text('Update password'), findsOneWidget);
      expect(
        find.text(
          'Use 8 or more characters with a mix of letters and numbers.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('short password shows an inline error', (tester) async {
      await pumpAuthScreen(
        tester,
        ChangePasswordScreen(onUpdated: () {}),
      );

      await tester.enterText(find.byType(TextFormField).at(0), 'short');
      await tester.enterText(find.byType(TextFormField).at(1), 'short');
      await tester.ensureVisible(find.text('Update password'));
      await tester.tap(find.text('Update password'));
      await tester.pumpAndSettle();

      expect(find.text('Use at least 8 characters.'), findsOneWidget);
    });

    testWidgets('mismatched passwords show an inline error', (tester) async {
      var updated = false;
      await pumpAuthScreen(
        tester,
        ChangePasswordScreen(onUpdated: () => updated = true),
      );

      await tester.enterText(find.byType(TextFormField).at(0), 'password123');
      await tester.enterText(find.byType(TextFormField).at(1), 'different99');
      await tester.ensureVisible(find.text('Update password'));
      await tester.tap(find.text('Update password'));
      await tester.pumpAndSettle();

      expect(find.text('The new passwords do not match.'), findsOneWidget);
      expect(updated, isFalse);
    });

    testWidgets('valid matching passwords update and show a SnackBar',
        (tester) async {
      var updated = false;
      await pumpAuthScreen(
        tester,
        ChangePasswordScreen(onUpdated: () => updated = true),
      );

      await tester.enterText(find.byType(TextFormField).at(0), 'password123');
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');
      await tester.ensureVisible(find.text('Update password'));
      await tester.tap(find.text('Update password'));
      await tester.pump();

      expect(updated, isTrue);
      expect(find.text('Password updated'), findsOneWidget);
    });
  });
}
