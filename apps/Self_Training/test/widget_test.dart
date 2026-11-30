import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:self_training/data.dart';
import 'package:self_training/main.dart';
import 'package:self_training/store.dart';

Future<Store> _freshStore() async {
  SharedPreferences.setMockInitialValues({});
  final store = Store();
  await store.load();
  return store;
}

Future<void> _pumpApp(WidgetTester tester, Store store) async {
  // Logical size 390x844: physical size is logical x devicePixelRatio.
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2.0;
  await tester.pumpWidget(SelfTrainingApp(store: store));
  await tester.pumpAndSettle();
}

Future<void> _ensureVisibleAndTap(
  WidgetTester tester,
  Finder finder,
) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('Today', () {
    testWidgets('shows Start Day 1 before starting, then Day 1', (
      tester,
    ) async {
      final store = await _freshStore();
      await _pumpApp(tester, store);

      expect(find.text('Start Day 1'), findsOneWidget);
      await _ensureVisibleAndTap(tester, find.text('Start Day 1'));
      expect(store.startDate, isNotNull);
      expect(find.text('Day 1 of 30'), findsOneWidget);
      expect(find.text('Warm-up'), findsOneWidget);
    });

    testWidgets('water +250 ml updates the litres text', (tester) async {
      final store = await _freshStore();
      await store.start();
      await _pumpApp(tester, store);

      expect(find.text('0.0 / 3.7 L'), findsOneWidget);
      await _ensureVisibleAndTap(tester, find.text('+250 ml'));
      expect(store.waterToday, 250);
      expect(find.text('0.3 / 3.7 L'), findsOneWidget);
    });

    testWidgets('30-day bar shows 30 segments', (tester) async {
      final store = await _freshStore();
      await store.start();
      await _pumpApp(tester, store);

      expect(find.text('30-Day Program'), findsOneWidget);
      expect(find.text('30 days left'), findsOneWidget);
    });
  });

  group('Plan', () {
    testWidgets('shows week carousel and muscle groups', (tester) async {
      final store = await _freshStore();
      await _pumpApp(tester, store);

      await _ensureVisibleAndTap(tester, find.text('Plan'));
      expect(find.text('This week'), findsOneWidget);
      expect(find.text('Push + Core'), findsOneWidget);
      for (final group in muscleGroups) {
        expect(find.text(group), findsWidgets);
      }
    });

    testWidgets('tapping an exercise tile opens its detail', (
      tester,
    ) async {
      final store = await _freshStore();
      await _pumpApp(tester, store);

      await _ensureVisibleAndTap(tester, find.text('Plan'));
      await _ensureVisibleAndTap(tester, find.text('Push-up').first);
      expect(find.text('How to do it'), findsOneWidget);
      expect(find.text('Sets × reps by week'), findsOneWidget);
      expect(find.text('Week 1'), findsOneWidget);
    });
  });

  group('Workout player', () {
    testWidgets('opens on warm-up, Done set ticks a set', (tester) async {
      final store = await _freshStore();
      await store.start();
      await _pumpApp(tester, store);

      // Open the player from the Today card's warm-up row.
      await _ensureVisibleAndTap(tester, find.text('Warm-up'));
      expect(find.text('Warm-up · 6 min'), findsOneWidget);

      // Skip to the first exercise.
      await _ensureVisibleAndTap(tester, find.text('Skip warm-up'));
      expect(find.text('Push-up'), findsOneWidget);
      expect(find.text('Set 1 of 3 · 8 incline'), findsOneWidget);

      await _ensureVisibleAndTap(tester, find.text('Done set'));
      expect(store.setsFor(1, 'pushup', 3), [true, false, false]);
      expect(find.text('Rest'), findsOneWidget);

      await _ensureVisibleAndTap(tester, find.text('Skip rest'));
      expect(find.text('Set 2 of 3 · 8 incline'), findsOneWidget);
    });

    testWidgets('Done set never unticks a set done before reopening', (
      tester,
    ) async {
      // fix.md #16: re-opening a workout must not un-tick a finished set.
      final store = await _freshStore();
      await store.start();
      await store.setDone(1, 'pushup', 0, 3);
      await _pumpApp(tester, store);

      await _ensureVisibleAndTap(
        tester,
        find.text('Session A — Push + Core'),
      );
      // Resumes at the first not-done set, not back at set 1.
      expect(find.text('Set 2 of 3 · 8 incline'), findsOneWidget);

      await _ensureVisibleAndTap(tester, find.text('Done set'));
      expect(store.setsFor(1, 'pushup', 3), [true, true, false]);
    });

    testWidgets('low-impact chip swaps the push-up image', (tester) async {
      final store = await _freshStore();
      await store.start();
      await _pumpApp(tester, store);

      await _ensureVisibleAndTap(
        tester,
        find.text('Session A — Push + Core'),
      );
      expect(find.text('Push-up'), findsOneWidget);
      await _ensureVisibleAndTap(
        tester,
        find.text('Low-impact: Incline push-up'),
      );
      expect(find.text('Incline push-up'), findsOneWidget);
      expect(store.hasSwap(1, 'pushup'), true);
    });
  });

  group('Diet', () {
    testWidgets('ticking a meal marks it eaten and updates macros', (
      tester,
    ) async {
      final store = await _freshStore();
      await _pumpApp(tester, store);

      await _ensureVisibleAndTap(tester, find.text('Diet'));
      expect(find.text("Today's meals"), findsOneWidget);
      expect(find.text('0 of 7 eaten'), findsOneWidget);

      await _ensureVisibleAndTap(tester, find.text('Breakfast').first);
      expect(store.mealsToday, ['breakfast']);
      expect(find.text('1 of 7 eaten'), findsOneWidget);
      expect(find.text('450 / 2200 kcal'), findsOneWidget);
    });
  });

  group('Progress', () {
    testWidgets('logging a weight shows it in the log', (tester) async {
      final store = await _freshStore();
      await _pumpApp(tester, store);

      await _ensureVisibleAndTap(tester, find.text('Progress'));
      final weightField = find.byWidgetPredicate(
        (w) =>
            w is TextField &&
            w.decoration?.hintText == "Today's weight (kg)",
      );
      await tester.enterText(weightField, '88.6');
      await _ensureVisibleAndTap(tester, find.text('Log'));
      expect(store.latestWeight, 88.6);
      expect(find.text('88.6 kg'), findsWidgets);
    });

    testWidgets('saving Day 1 test shows the comparison when Day 29 exists', (
      tester,
    ) async {
      final store = await _freshStore();
      await store.saveTest('day1', {
        'pushups': 12,
        'squats60s': 38,
        'plankSec': 45,
        'waistCm': 102,
      });
      await store.saveTest('day29', {
        'pushups': 20,
        'squats60s': 55,
        'plankSec': 75,
        'waistCm': 96,
      });
      await _pumpApp(tester, store);

      await _ensureVisibleAndTap(tester, find.text('Progress'));
      expect(find.text('Day 1 → Day 29'), findsOneWidget);
      expect(find.text('Push-ups: 12 → 20 '), findsOneWidget);
    });
  });

  group('goldens', () {
    // Asset images decode async, which makes golden captures flaky
    // (the avatar pixel-diffed between runs). Precaching them into the
    // image cache before capture makes the render deterministic.
    Future<void> precacheAll(WidgetTester tester) async {
      final context = tester.element(find.byType(Scaffold).first);
      final paths = <String>[
        for (final id in [
          'cover_push',
          'cover_legs',
          'cover_hiit',
          'cover_back',
          'cover_recovery',
          'cover_diet',
          'cover_water',
          'avatar',
        ])
          'assets/images/covers/$id.png',
        for (final ex in exercises)
          if (ex.inLibrary) ex.image,
      ];
      await tester.runAsync(() async {
        for (final path in paths) {
          await precacheImage(AssetImage(path), context);
        }
      });
      await tester.pumpAndSettle();
    }

    // Goldens are generated on Linux; font/image rendering differs on
    // macOS, so the pixel diffs there are noise (fix.md #13).
    final bool goldenSkip = !Platform.isLinux;

    testWidgets('today before start', (tester) async {
      final store = await _freshStore();
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2.0;
      await tester.pumpWidget(SelfTrainingApp(store: store));
      await tester.pumpAndSettle();
      await precacheAll(tester);
      await expectLater(
        find.byType(Scaffold).first,
        matchesGoldenFile('goldens/today_start_390x844.png'),
      );
    }, skip: goldenSkip);

    testWidgets('plan screen', (tester) async {
      final store = await _freshStore();
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2.0;
      await tester.pumpWidget(SelfTrainingApp(store: store));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Plan'));
      await tester.pumpAndSettle();
      await precacheAll(tester);
      await expectLater(
        find.byType(Scaffold).first,
        matchesGoldenFile('goldens/plan_390x844.png'),
      );
    }, skip: goldenSkip);
  });
}
