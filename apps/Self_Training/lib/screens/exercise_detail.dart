import 'package:flutter/material.dart';

import '../data.dart';
import '../main.dart';
import '../store.dart';
import 'workout.dart';

/// Exercise detail — big image card, muscle chips, how-to steps,
/// week 1–4 sets/reps table, low-impact note.
class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({
    super.key,
    required this.store,
    required this.exercise,
  });

  final Store store;
  final Exercise exercise;

  /// Which sessions include this exercise.
  List<String> get _inSessions {
    final ids = <String>[];
    for (final s in [sessionA, sessionB, sessionC, sessionD]) {
      if (s.items.any((i) => i.exerciseId == exercise.id)) {
        ids.add('Session ${s.id} — ${s.name}');
      }
    }
    return ids;
  }

  @override
  Widget build(BuildContext context) {
    final steps = exercise.cue
        .split('. ')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    // Find the week plans for this exercise (first session that has it).
    SessionItem? item;
    for (final s in [sessionA, sessionB, sessionC, sessionD]) {
      for (final i in s.items) {
        if (i.exerciseId == exercise.id) item = i;
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: T.ink),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          exercise.name,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: T.ink,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 300,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: T.neutral,
                  borderRadius: BorderRadius.circular(T.radiusCard),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(T.radiusCard),
                  // Whole picture visible (fix.md #11): contain, not cover.
                  child: Image.asset(
                    exercise.image,
                    width: double.infinity,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(exercise.name, style: T.headline),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: exercise.muscles
                    .map(
                      (m) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: T.neutral,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          m,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 20),
              const Text('How to do it', style: T.sectionTitle),
              const SizedBox(height: 12),
              ...steps.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: T.neutral,
                      borderRadius: BorderRadius.circular(12),
                      border: const Border(
                        left: BorderSide(color: T.blue, width: 3),
                      ),
                    ),
                    child: Text(
                      s.endsWith('.') ? s : '$s.',
                      style: const TextStyle(fontSize: 14, height: 1.5),
                    ),
                  ),
                ),
              ),
              if (exercise.lowImpact != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: T.lime,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.swap_horiz,
                        size: 20,
                        color: T.limeDark,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Low-impact swap: ${exercise.lowImpact}. Use it on any day your joints hurt.',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: T.limeDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (item != null) ...[
                const SizedBox(height: 20),
                const Text('Sets × reps by week', style: T.sectionTitle),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: T.neutral,
                    borderRadius: BorderRadius.circular(T.radiusThumb),
                  ),
                  child: Column(
                    children: [
                      for (var w = 1; w <= 4; w++)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Text(
                                'Week $w',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  '${item.forWeek(w).sets} × ${item.forWeek(w).target}',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              if (_inSessions.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'In: ${_inSessions.join(' · ')}',
                  style: T.body,
                ),
              ],
              const SizedBox(height: 20),
              Center(
                child: BlackButton(
                  label: 'Open today\'s workout',
                  icon: Icons.play_arrow,
                  onTap: () {
                    if (store.startDate == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Tap "Start Day 1" on the Today tab first.',
                          ),
                        ),
                      );
                      return;
                    }
                    final day = store.currentDay.clamp(1, 30);
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => WorkoutPlayerScreen(
                          store: store,
                          day: day,
                          session: sessionForDay(day, store.startDate!),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
