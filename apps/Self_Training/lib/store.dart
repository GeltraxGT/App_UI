import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// On-phone storage for Self_Training — exercise.md section 7.
/// Whole state is one JSON blob in shared_preferences (~5 KB).
/// Move to sqflite only if history grows past one program or needs queries.
class Store extends ChangeNotifier {
  static const _key = 'self_training_v1';
  late SharedPreferences _prefs;
  Map<String, dynamic> data = {
    'version': 1,
    'days': {},
    'water': {},
    'meals': {},
    'weight': {},
    'tests': {},
  };

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs.getString(_key);
    if (raw != null) data = jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> _save() async {
    await _prefs.setString(_key, jsonEncode(data));
    notifyListeners();
  }

  // ---- dates ----
  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
  static String dateKey(DateTime d) =>
      _dateOnly(d).toIso8601String().substring(0, 10);
  DateTime? get startDate =>
      data['startDate'] == null ? null : DateTime.parse(data['startDate']);

  /// 0 = not started, 1..30 = program day, 31+ = finished.
  int get currentDay {
    final s = startDate;
    if (s == null) return 0;
    return _dateOnly(DateTime.now()).difference(s).inDays + 1;
  }

  int weekOf(int day) => ((day - 1) ~/ 7 + 1).clamp(1, 4);

  Future<void> start() {
    data['startDate'] = dateKey(DateTime.now());
    return _save();
  }

  // ---- ticks ----
  Map<String, dynamic> _day(int d) => (data['days'] as Map).putIfAbsent(
    '$d',
    () => {'sets': {}, 'done': [], 'swaps': {}, 'finished': false},
  );

  Future<void> tickSet(int day, String exId, int setIndex, int totalSets) {
    final sets = (_day(day)['sets'] as Map).putIfAbsent(
      exId,
      () => List.filled(totalSets, false),
    ) as List;
    sets[setIndex] = !(sets[setIndex] as bool);
    final done = _day(day)['done'] as List;
    done.remove(exId);
    if (sets.every((s) => s == true)) done.add(exId);
    return _save();
  }

  /// Sets one set to done (never toggles). Re-opening a workout must
  /// never un-tick a finished set (fix.md #16).
  Future<void> setDone(int day, String exId, int setIndex, int totalSets) {
    final sets = (_day(day)['sets'] as Map).putIfAbsent(
      exId,
      () => List.filled(totalSets, false),
    ) as List;
    sets[setIndex] = true;
    final done = _day(day)['done'] as List;
    done.remove(exId);
    if (sets.every((s) => s == true)) done.add(exId);
    return _save();
  }

  /// Ticks a whole exercise (used from the Today list / detail screen).
  Future<void> tickExercise(int day, String exId) {
    final done = _day(day)['done'] as List;
    done.contains(exId) ? done.remove(exId) : done.add(exId);
    return _save();
  }

  bool isExerciseDone(int day, String exId) =>
      ((_day(day)['done'] as List?) ?? []).contains(exId);

  List<bool> setsFor(int day, String exId, int totalSets) {
    final raw = (_day(day)['sets'] as Map)[exId] as List?;
    if (raw == null) return List.filled(totalSets, false);
    return [for (final v in raw) v == true];
  }

  Future<void> recordSwap(int day, String fromId, String toId) {
    (_day(day)['swaps'] as Map)[fromId] = toId;
    return _save();
  }

  bool hasSwap(int day, String exId) =>
      ((_day(day)['swaps'] as Map?) ?? {}).containsKey(exId);

  Future<void> finishDay(int day) {
    _day(day)['finished'] = true;
    return _save();
  }

  bool isFinished(int day) => (data['days'] as Map)['$day']?['finished'] == true;

  List<int> missedDays() => [
    for (var d = 1; d < currentDay && d <= 30; d++) if (!isFinished(d)) d,
  ];

  int get streak {
    var d = isFinished(currentDay) ? currentDay : currentDay - 1;
    var n = 0;
    while (d >= 1 && isFinished(d)) {
      n++;
      d--;
    }
    return n;
  }

  int get finishedCount =>
      [for (var d = 1; d <= 30; d++) if (isFinished(d)) d].length;

  // ---- water / meals / weight (by date) ----
  int get waterToday => (data['water'] as Map)[dateKey(DateTime.now())] ?? 0;

  Future<void> addWater(int ml) {
    final k = dateKey(DateTime.now());
    (data['water'] as Map)[k] = (waterToday + ml).clamp(0, 10000);
    return _save();
  }

  List<String> get mealsToday {
    final raw = (data['meals'] as Map)[dateKey(DateTime.now())] as List?;
    return raw == null ? [] : [for (final m in raw) m as String];
  }

  Future<void> toggleMeal(String meal) {
    final list = (data['meals'] as Map).putIfAbsent(
      dateKey(DateTime.now()),
      () => [],
    ) as List;
    list.contains(meal) ? list.remove(meal) : list.add(meal);
    return _save();
  }

  Future<void> logWeight(double kg) {
    (data['weight'] as Map)[dateKey(DateTime.now())] = kg;
    return _save();
  }

  /// Latest logged weight, or null if none logged yet.
  double? get latestWeight {
    final weights = data['weight'] as Map;
    if (weights.isEmpty) return null;
    final keys = weights.keys.cast<String>().toList()..sort();
    return (weights[keys.last] as num).toDouble();
  }

  List<(String, double)> get weightLog {
    final weights = data['weight'] as Map;
    final keys = weights.keys.cast<String>().toList()..sort();
    return [
      for (final k in keys) (k, (weights[k] as num).toDouble()),
    ];
  }

  // ---- Day 1 / Day 29 tests ----
  Map<String, dynamic>? test(String which) {
    final raw = (data['tests'] as Map)[which];
    return raw == null ? null : Map<String, dynamic>.from(raw as Map);
  }

  Future<void> saveTest(String which, Map<String, num> values) {
    (data['tests'] as Map)[which] = values;
    return _save();
  }

  Future<void> reset() {
    data = {
      'version': 1,
      'days': {},
      'water': {},
      'meals': {},
      'weight': {},
      'tests': {},
    };
    return _save();
  }

  /// Start the program again: new start date, fresh day ticks, but keep
  /// weight, water, meals and test history.
  Future<void> restart() {
    data['startDate'] = dateKey(DateTime.now());
    data['days'] = {};
    return _save();
  }
}
