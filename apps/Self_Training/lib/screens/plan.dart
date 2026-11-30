import 'package:flutter/material.dart';

import '../data.dart';
import '../main.dart';
import '../store.dart';
import '../widgets/week_carousel.dart';
import 'exercise_detail.dart';

/// Plan — Gallery_UI patterns: "This week" carousel of session cover
/// cards (72% width, bottom gradient + label), then one carousel per
/// muscle group of 150×150 exercise tiles with caption.
class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key, required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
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
            WeekCarousel(store: store),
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
              // Whole picture visible (fix.md #11): contain on neutral,
              // so tiles never show half a body.
              child: Container(
                color: T.neutral,
                width: 150,
                height: 150,
                child: Image.asset(
                  exercise.image,
                  width: 150,
                  height: 150,
                  fit: BoxFit.contain,
                ),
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
