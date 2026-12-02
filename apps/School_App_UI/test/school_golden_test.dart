import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_ui/main.dart';

/// Signs in through the mock login (splash auto-advances to it).
Future<void> _signIn(WidgetTester tester) async {
  // Splash auto-advances after ~2 s; pumpAndSettle alone does not advance
  // the fake clock far enough for a bare Timer, so pump past it explicitly.
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField).at(0), '9876543210');
  await tester.enterText(find.byType(TextField).at(1), 'password123');
  await tester.tap(find.text('Sign in'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Role selector golden at 390x844', (tester) async {
    // Logical size 390x844: physical size is logical x devicePixelRatio.
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SchoolApp());
    await _signIn(tester);
    await expectLater(
      find.byType(RoleSelectScreen),
      matchesGoldenFile('goldens/role_select_390x844.png'),
    );
  });

  testWidgets('Teacher home golden at 390x844', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SchoolApp());
    await _signIn(tester);
    await tester.tap(find.text('Open Teacher Portal'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(TeacherShell),
      matchesGoldenFile('goldens/teacher_home_390x844.png'),
    );
  });
}
