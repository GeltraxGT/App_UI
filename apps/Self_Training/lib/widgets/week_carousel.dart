import 'package:flutter/material.dart';

import '../data.dart';
import '../main.dart';
import '../store.dart';
import '../screens/workout.dart';

/// "This week" carousel of session cover cards — shared by the Plan
/// screen and the Today start screen (fix.md #12).
class WeekCarousel extends StatelessWidget {
  const WeekCarousel({super.key, required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    return SizedBox(
      height: 180,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
        itemCount: weekSessions.length,
        separatorBuilder: (_, _) => const SizedBox(width: T.cardGap),
        itemBuilder: (context, i) {
          final session = weekSessions[i];
          return _SessionCard(
            width: screenWidth * 0.72,
            session: session,
            onTap: () => _openSession(context, session),
          );
        },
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
              // Figure in the top half so the title never covers it.
              Image.asset(
                session.cover,
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.6),
              ),
              Container(
                decoration: const BoxDecoration(
                  // Darker gradient (fix.md #5): white text on light
                  // cover images was unreadable.
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xB3000000)],
                    stops: [0.35, 1.0],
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
                      session.id == 'R' ? 'Recovery' : session.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      session.id == 'R'
                          ? '${session.subtitle} · ${session.minutes}'
                          : 'Session ${session.id} · ${session.subtitle} · ${session.minutes}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
