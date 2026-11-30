import 'package:flutter/material.dart';

import '../data.dart';
import '../main.dart';
import '../store.dart';
import '../widgets/water_fill.dart';
import '../widgets/week_carousel.dart';
import 'workout.dart';

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _dateLabel(DateTime d) => '${_months[d.month - 1]} ${d.day}';

/// Home (Today) — Learning_UI layout: avatar + search + bell top bar,
/// lime today card, two-up row (Water / Calories), 30-day program card.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store, required this.onSearch});

  final Store store;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final day = store.currentDay;
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            _buildTopBar(context),
            const SizedBox(height: 20),
            if (store.startDate == null) ...[
              _buildStartCard(context),
              // First screen was half empty (fix.md #12): show what's
              // coming — the same "This week" carousel as Plan.
              const SizedBox(height: 28),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: T.sidePadding),
                child: Text('This week', style: T.sectionTitle),
              ),
              const SizedBox(height: 16),
              WeekCarousel(store: store),
            ] else if (day > 30) ...[
              _buildCompleteCard(context),
            ] else ...[
              _buildTodayCard(context, day, now),
              const SizedBox(height: 16),
              _buildTwoUpRow(context),
              const SizedBox(height: 20),
              _buildProgramCard(context, day),
            ],
            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: Text(
                'Safety: at 90 kg, jumping moves load the knees. Every jump '
                'has a low-impact swap — use it on sore days. Stop on chest '
                'pain, dizziness or sharp joint pain.',
                style: TextStyle(fontSize: 12, color: T.muted, height: 1.5),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 24,
            backgroundImage: AssetImage('assets/images/covers/avatar.png'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Good ${_greeting()}',
                  style: const TextStyle(fontSize: 13, color: T.muted),
                ),
                Text(
                  store.startDate == null
                      ? 'Ready to train?'
                      : 'Day ${store.currentDay} of 30',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: T.ink,
                  ),
                ),
              ],
            ),
          ),
          CircleIconButton(icon: Icons.search, onTap: onSearch),
          const SizedBox(width: 12),
          CircleIconButton(
            icon: Icons.notifications_outlined,
            onTap: () => _showMissedDialog(context),
          ),
        ],
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'morning';
    if (h < 17) return 'afternoon';
    return 'evening';
  }

  void _showMissedDialog(BuildContext context) {
    final missed = store.missedDays();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Your program'),
        content: Text(
          missed.isEmpty
              ? 'No missed days — nice work. Streak: ${store.streak} day(s).'
              : '${missed.length} missed day(s): ${missed.join(', ')}. '
                    'Tap a segment in the 30-day bar to catch up.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildStartCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: T.lime,
          borderRadius: BorderRadius.circular(T.radiusBig),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '30-Day Intense\nBodyweight Plan',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: T.limeDark,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'No equipment. 6 days a week. Push, legs, HIIT, back — '
              'with a low-impact swap for every jump.',
              style: TextStyle(fontSize: 14, color: T.limeMuted, height: 1.4),
            ),
            const SizedBox(height: 16),
            Row(
              children: const [
                Expanded(
                  child: _StartStat(value: '2,200', label: 'kcal / day'),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _StartStat(value: '130 g', label: 'protein / day'),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _StartStat(value: '3.7 L', label: 'water / day'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            BlackButton(
              label: 'Start Day 1',
              icon: Icons.play_arrow,
              onTap: () async {
                await store.start();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Day 1 starts today. Go!')),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayCard(BuildContext context, int day, DateTime now) {
    final session = sessionForDay(day, store.startDate!);
    final week = store.weekOf(day);
    final missed = store.missedDays();
    final finished = store.isFinished(day);
    final hasTicks =
        ((store.data['days'] as Map)['$day']?['sets'] as Map?)?.isNotEmpty ==
        true;
    final sessionDone = session.items.every(
      (item) => store.isExerciseDone(day, item.exerciseId),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (missed.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4E0),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 18,
                    color: Color(0xFF8A5A00),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${missed.length} missed day(s) — tap a segment below to catch up.',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF8A5A00),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: T.lime,
              borderRadius: BorderRadius.circular(T.radiusBig),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 96,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Day $day',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: T.limeDark,
                        ),
                      ),
                      Text(
                        '${_weekdays[now.weekday - 1]} · ${_dateLabel(now)}',
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: T.limeMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Week $week',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: T.limeDark,
                        ),
                      ),
                      Text(
                        session.id == 'R'
                            ? 'Recovery'
                            : session.id == 'T'
                            ? 'Test day'
                            : 'Session ${session.id}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: T.limeMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    children: [
                      _TodayItem(
                        title: 'Warm-up',
                        time: '6 min',
                        accent: const Color(0xFFF472B6),
                        done: hasTicks || finished,
                        onTap: () => _openPlayer(context, day, 0),
                      ),
                      const SizedBox(height: 8),
                      _TodayItem(
                        title:
                            '${session.id == 'R' || session.id == 'T' ? '' : 'Session ${session.id} — '}${session.name}',
                        time: session.minutes,
                        accent: T.blue,
                        done: sessionDone || finished,
                        onTap: () => _openPlayer(context, day, 1),
                      ),
                      const SizedBox(height: 8),
                      Opacity(
                        opacity: finished ? 1 : 0.45,
                        child: _TodayItem(
                          title: 'Cool-down',
                          time: '5 min',
                          accent: const Color(0xFF34D399),
                          done: finished,
                          onTap: () => _openPlayer(
                            context,
                            day,
                            session.items.length + 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openPlayer(BuildContext context, int day, int step) {
    final session = sessionForDay(day, store.startDate!);
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => WorkoutPlayerScreen(
          store: store,
          day: day,
          session: session,
          initialStep: step,
        ),
      ),
    );
  }

  Widget _buildTwoUpRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
      // Same height for both cards (fix.md #7).
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _buildWaterCard(context)),
            const SizedBox(width: T.cardGap),
            Expanded(child: _buildCaloriesCard()),
          ],
        ),
      ),
    );
  }

  Widget _buildWaterCard(BuildContext context) {
    final ml = store.waterToday;
    final litres = (ml / 1000).toStringAsFixed(1);
    return Container(
      decoration: BoxDecoration(
        color: T.pink,
        borderRadius: BorderRadius.circular(T.radiusBig),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Water rises from the bottom as you drink (0 → 3.7 L).
          Positioned.fill(child: WaterFill(level: ml / 3700)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: _waterContent(context, litres),
          ),
        ],
      ),
    );
  }

  Widget _waterContent(BuildContext context, String litres) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(T.radiusThumb),
          child: Image.asset(
            'assets/images/covers/cover_water.png',
            height: 96,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '$litres / 3.7 L',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const Text(
          'Water today',
          style: TextStyle(fontSize: 13, color: T.muted),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onLongPress: () async {
            await store.addWater(-250);
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Removed 250 ml')));
            }
          },
          child: BlackButton(
            label: '+250 ml',
            onTap: () => store.addWater(250),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Long-press to undo',
          style: TextStyle(fontSize: 11, color: T.ink),
        ),
      ],
    );
  }

  Widget _buildCaloriesCard() {
    final eaten = store.mealsToday.fold<int>(
      0,
      (sum, id) => sum + meals.firstWhere((m) => m.id == id).kcal,
    );
    final protein = store.mealsToday.fold<int>(
      0,
      (sum, id) => sum + meals.firstWhere((m) => m.id == id).protein,
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [T.blueLight, T.blueMid],
        ),
        borderRadius: BorderRadius.circular(T.radiusBig),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$eaten',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1F2A44),
            ),
          ),
          const Text(
            '/ 2,200 kcal eaten',
            style: TextStyle(fontSize: 14, color: Color(0xFF3D4E6B)),
          ),
          Text(
            '$protein / 130 g protein',
            style: const TextStyle(fontSize: 14, color: Color(0xFF3D4E6B)),
          ),
          const Spacer(),
          Align(
            alignment: Alignment.bottomRight,
            child: T.progressRing(
              value: eaten / calorieTarget,
              icon: Icons.local_fire_department,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgramCard(BuildContext context, int day) {
    // Count today as left until it's finished (fix.md #15).
    final done = store.finishedCount;
    final daysLeft = 30 - done;
    final week = day.clamp(1, 30) > 28
        ? 'Test days'
        : 'Week ${store.weekOf(day)} of 4';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: T.neutral,
          borderRadius: BorderRadius.circular(T.radiusBig),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: title + where you are, progress ring on the right.
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('30-Day Program', style: T.sectionTitle),
                      const SizedBox(height: 2),
                      Text('$week · Day ${day.clamp(1, 30)}', style: T.body),
                    ],
                  ),
                ),
                _ProgressRing(done: done),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _StatPill(
                  icon: Icons.local_fire_department,
                  color: const Color(0xFFF97316),
                  label: '${store.streak} streak',
                ),
                const SizedBox(width: 8),
                _StatPill(
                  icon: Icons.check_circle,
                  color: T.blue,
                  label: '$done done',
                ),
                const SizedBox(width: 8),
                _StatPill(
                  icon: Icons.hourglass_bottom,
                  color: T.muted,
                  label: '$daysLeft left',
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Week grid: 4 rows of 7 days + the two test/recovery days.
            for (var w = 0; w < 5; w++) ...[
              Row(
                children: [
                  SizedBox(
                    width: 30,
                    child: Text(
                      w < 4 ? 'W${w + 1}' : 'End',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: T.muted,
                      ),
                    ),
                  ),
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: w * 7 + i + 1 <= 30
                          ? _dayDot(context, w * 7 + i + 1, day)
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
              if (w < 4) const SizedBox(height: 6),
            ],
            const SizedBox(height: 12),
            const Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                _Legend(color: T.blue, label: 'Done'),
                _Legend(color: T.ink, label: 'Today'),
                _Legend(color: Color(0xFFE5E5E5), label: 'Missed'),
                _Legend(color: T.lime, label: 'Rest / test'),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Tap a day to open it — missed days can be caught up.',
              style: TextStyle(fontSize: 12, color: T.muted),
            ),
          ],
        ),
      ),
    );
  }

  /// One day circle in the program grid.
  Widget _dayDot(BuildContext context, int d, int today) {
    final isDone = store.isFinished(d);
    final isToday = d == today;
    final isMissed = d < today && !isDone;
    final special = sessionForDay(d, store.startDate!).id;
    final isRest = special == 'R' || special == 'T';
    final Color fill;
    final Color fg;
    if (isDone) {
      fill = T.blue;
      fg = Colors.white;
    } else if (isToday) {
      fill = T.ink;
      fg = Colors.white;
    } else if (isMissed) {
      fill = const Color(0xFFE5E5E5);
      fg = T.muted;
    } else if (isRest) {
      fill = T.lime;
      fg = T.limeDark;
    } else {
      fill = Colors.white;
      fg = T.ink;
    }
    return Padding(
      padding: const EdgeInsets.all(3),
      child: AspectRatio(
        aspectRatio: 1,
        child: Semantics(
          button: true,
          label:
              'Day $d${isDone
                  ? ', done'
                  : isToday
                  ? ', today'
                  : isMissed
                  ? ', missed'
                  : ''}',
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => _onSegmentTap(context, d),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              decoration: BoxDecoration(
                color: fill,
                shape: BoxShape.circle,
                border: isToday
                    ? Border.all(color: T.lime, width: 3)
                    : fill == Colors.white
                    ? Border.all(color: const Color(0xFFE5E5E5))
                    : null,
              ),
              alignment: Alignment.center,
              child: isDone
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : Text(
                      '$d',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  void _onSegmentTap(BuildContext context, int d) {
    final day = store.currentDay;
    if (d > day) {
      final date = store.startDate!.add(Duration(days: d - 1));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Day $d unlocks on ${_dateLabel(date)}.')),
      );
      return;
    }
    _openPlayer(context, d, 1);
  }

  Widget _buildCompleteCard(BuildContext context) {
    final day1 = store.test('day1');
    final day29 = store.test('day29');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: T.lime,
          borderRadius: BorderRadius.circular(T.radiusBig),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Program complete 🎉',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: T.limeDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${store.finishedCount} of 30 days finished. '
              '${day1 != null && day29 != null ? 'Push-ups ${day1['pushups']} → ${day29['pushups']}, plank ${day1['plankSec']} s → ${day29['plankSec']} s.' : 'Compare your Day 1 and Day 29 tests on the Progress tab.'}',
              style: const TextStyle(
                fontSize: 14,
                color: T.limeMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            BlackButton(
              label: 'Start again',
              icon: Icons.refresh,
              onTap: () async {
                await store.restart();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('New program started — Day 1 today.'),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StartStat extends StatelessWidget {
  const _StartStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: T.limeDark,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 12, color: T.limeMuted)),
      ],
    );
  }
}

class _TodayItem extends StatelessWidget {
  const _TodayItem({
    required this.title,
    required this.time,
    required this.accent,
    required this.done,
    required this.onTap,
  });

  final String title;
  final String time;
  final Color accent;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border(left: BorderSide(color: accent, width: 3)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    time,
                    style: const TextStyle(fontSize: 12, color: T.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              done ? Icons.check_circle : Icons.chevron_right,
              size: 20,
              color: done ? const Color(0xFF4C9A52) : T.grey,
            ),
          ],
        ),
      ),
    );
  }
}

/// Circular "x / 30" progress ring for the program card.
class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.done});

  final int done;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 60,
      height: 60,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: done / 30),
              duration: const Duration(milliseconds: 800),
              builder: (context, v, _) => CircularProgressIndicator(
                value: v,
                strokeWidth: 6,
                strokeCap: StrokeCap.round,
                backgroundColor: const Color(0xFFE5E5E5),
                valueColor: const AlwaysStoppedAnimation(T.blue),
              ),
            ),
          ),
          Text(
            '${(done / 30 * 100).round()}%',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: T.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: T.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: T.muted)),
      ],
    );
  }
}
