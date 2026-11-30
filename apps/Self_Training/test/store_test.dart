import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:self_training/store.dart';

void main() {
  test('setDone sets true and never unticks', () async {
    SharedPreferences.setMockInitialValues({});
    final s = Store();
    await s.load();
    await s.start();

    await s.setDone(1, 'squat', 0, 2);
    expect(s.setsFor(1, 'squat', 2), [true, false]);
    // Calling it again must NOT toggle the set back off (fix.md #16).
    await s.setDone(1, 'squat', 0, 2);
    expect(s.setsFor(1, 'squat', 2), [true, false]);

    await s.setDone(1, 'squat', 1, 2);
    expect((s.data['days']['1']['done'] as List).contains('squat'), true);
  });

  test('day count, ticks, streak, water persist', () async {
    final start = DateTime.now().subtract(const Duration(days: 4)); // today = Day 5
    SharedPreferences.setMockInitialValues({});
    final s = Store();
    await s.load();
    s.data['startDate'] = Store.dateKey(start);
    expect(s.currentDay, 5);
    expect(s.weekOf(5), 1);
    expect(s.weekOf(29), 4);

    await s.tickSet(5, 'squat', 0, 2);
    await s.tickSet(5, 'squat', 1, 2);
    expect((s.data['days']['5']['done'] as List).contains('squat'), true);

    for (final d in [3, 4]) {
      await s.finishDay(d);
    }
    expect(s.streak, 2); // Day 5 not finished yet → count from Day 4
    expect(s.missedDays(), [1, 2]);

    await s.addWater(250);
    final reloaded = Store();
    await reloaded.load(); // same mock prefs → data survived
    expect(reloaded.waterToday, 250);
  });

  test('exercise ticks, swaps, meals, weight, tests', () async {
    SharedPreferences.setMockInitialValues({});
    final s = Store();
    await s.load();
    await s.start();
    expect(s.currentDay, 1);

    await s.tickExercise(1, 'pushup');
    expect(s.isExerciseDone(1, 'pushup'), true);
    await s.recordSwap(1, 'jump_squat', 'squat');
    expect(s.hasSwap(1, 'jump_squat'), true);

    await s.toggleMeal('breakfast');
    expect(s.mealsToday, ['breakfast']);
    await s.logWeight(88.6);
    expect(s.latestWeight, 88.6);
    expect(s.weightLog.length, 1);

    await s.saveTest('day1', {
      'pushups': 12,
      'squats60s': 38,
      'plankSec': 45,
      'waistCm': 102,
    });
    expect(s.test('day1')?['pushups'], 12);
    expect(s.test('day29'), null);

    await s.finishDay(1);
    expect(s.isFinished(1), true);
    expect(s.finishedCount, 1);
    expect(s.streak, 1);

    await s.reset();
    expect(s.currentDay, 0);
    expect(s.waterToday, 0);
  });
}
