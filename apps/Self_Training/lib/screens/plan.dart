import 'package:flutter/material.dart';

import '../data.dart';
import '../main.dart';
import '../store.dart';
import 'exercise_detail.dart';
import 'workout.dart';

/// Plan — Gallery_UI patterns: "This week" carousel of session cover
/// cards (72% width, bottom gradient + label), then one carousel per
/// muscle group of 150×150 exercise tiles with caption.
class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key, required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: Text('Plan', style: T.headline),
            ),
            const SizedBox(height: 4),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: Text(
                '30 days · 6 days a week · no equipment',
                style: T.body,
              ),
            ),
            const SizedBox(height: 24),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: Text('This week', style: T.sectionTitle),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: T.sidePadding,
                ),
                itemCount: weekSessions.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: T.cardGap),
                itemBuilder: (context, i) {
                  final session = weekSessions[i];
                  return _SessionCard(
                    width: screenWidth * 0.72,
                    session: session,
                    onTap: () => _openSession(context, session),
                  );
                },
              ),
            ),
            const SizedBox(height: 28),
            for (final group in muscleGroups) ...[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: T.sidePadding,
                ),
                child: Text(group, style: T.sectionTitle),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: T.sidePadding,
                  ),
                  itemCount: exercisesForGroup(group).length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: T.cardGap),
                  itemBuilder: (context, i) {
                    final ex = exercisesForGroup(group)[i];
                    return _ExerciseTile(
                      exercise: ex,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => ExerciseDetailScreen(
                            store: store,
                            exercise: ex,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 28),
            ],
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _openSession(BuildContext context, Session session) {
    if (store.startDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tap "Start Day 1" on the Today tab first.'),
        ),
      );
      return;
    }
    final day = store.currentDay.clamp(1, 30);
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            WorkoutPlayerScreen(store: store, day: day, session: session),
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({
    required this.width,
    required this.session,
    required this.onTap,
  });

  final double width;
  final Session session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(T.radiusCard),
      child: SizedBox(
        width: width,
        height: 180,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(T.radiusCard),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(session.cover, fit: BoxFit.cover),
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0x66000000)],
                    stops: [0.55, 1.0],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.id == 'R'
                          ? 'Recovery'
                          : 'Session ${session.id} · ${session.name}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '${session.subtitle} · ${session.minutes}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  const _ExerciseTile({required this.exercise, required this.onTap});

  final Exercise exercise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(T.radiusThumb),
      child: SizedBox(
        width: 150,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(T.radiusThumb),
              child: Image.asset(
                exercise.image,
                width: 150,
                height: 150,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              exercise.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
