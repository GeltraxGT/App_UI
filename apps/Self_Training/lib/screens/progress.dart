import 'package:flutter/material.dart';

import '../data.dart';
import '../main.dart';
import '../store.dart';

/// Progress — weight card with ring toward the 70 kg goal, streak card,
/// Day 1 / Day 29 test form, weight log, reset.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key, required this.store});

  final Store store;

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final _weightController = TextEditingController();
  final Map<String, TextEditingController> _day1 = {};
  final Map<String, TextEditingController> _day29 = {};

  static const _fields = [
    ('pushups', 'Max push-ups (1 set)'),
    ('squats60s', 'Max squats in 60 s'),
    ('plankSec', 'Plank hold (seconds)'),
    ('waistCm', 'Waist at navel (cm)'),
  ];

  @override
  void initState() {
    super.initState();
    for (final (key, _) in _fields) {
      _day1[key] = TextEditingController();
      _day29[key] = TextEditingController();
    }
    _fillFromStore();
  }

  void _fillFromStore() {
    for (final (key, _) in _fields) {
      final d1 = widget.store.test('day1');
      final d29 = widget.store.test('day29');
      _day1[key]!.text = d1?[key]?.toString() ?? '';
      _day29[key]!.text = d29?[key]?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    for (final c in [..._day1.values, ..._day29.values]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final latest = store.latestWeight ?? startWeightKg;
    final progress = ((startWeightKg - latest) / (startWeightKg - goalWeightKg))
        .clamp(0.0, 1.0);
    final day1 = store.test('day1');
    final day29 = store.test('day29');

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: Text('Progress', style: T.headline),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: Text(
                store.startDate == null
                    ? 'Start Day 1 to begin tracking.'
                    : 'Day ${store.currentDay.clamp(1, 30)} of 30 · ${store.finishedCount} days finished',
                style: T.body,
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
              // Same height for both cards (fix.md #7).
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _weightCard(latest, progress)),
                    const SizedBox(width: T.cardGap),
                    Expanded(child: _streakCard()),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: Text('Day 1 vs Day 29 test', style: T.sectionTitle),
            ),
            const SizedBox(height: 4),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: Text(
                'Test on Day 1 and again on Day 29: max push-ups, max squats in 60 s, plank hold, waist.',
                style: T.body,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: _testForm(),
            ),
            if (day1 != null && day29 != null) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: T.sidePadding,
                ),
                child: _comparison(day1, day29),
              ),
            ],
            const SizedBox(height: 28),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: Text('Weight log', style: T.sectionTitle),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: _weightLog(),
            ),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: Center(
                child: TextButton.icon(
                  onPressed: () => _confirmReset(context),
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  label: const Text(
                    'Reset program',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: Text(
                'Reset deletes every tick, water, meal and test on this phone. Photos stay in your gallery.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: T.muted),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _weightCard(double latest, double progress) {
    // Tapping the card logs a weight (fix.md #14): the entry field
    // used to sit far down the page and the scale icon did nothing.
    return InkWell(
      onTap: () => _showWeightSheet(context),
      borderRadius: BorderRadius.circular(T.radiusBig),
      child: Container(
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
              '${latest.toStringAsFixed(1)} kg',
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1F2A44),
              ),
            ),
            const Text(
              'Goal 70 kg',
              style: TextStyle(fontSize: 14, color: Color(0xFF3D4E6B)),
            ),
            const Text(
              'Tap to log weight',
              style: TextStyle(fontSize: 12, color: Color(0xFF3D4E6B)),
            ),
            const Spacer(),
            Align(
              alignment: Alignment.bottomRight,
              child: T.progressRing(
                value: progress,
                icon: Icons.monitor_weight_outlined,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Bottom sheet with the weight field (fix.md #14).
  Future<void> _showWeightSheet(BuildContext context) async {
    final controller = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: T.sidePadding,
          right: T.sidePadding,
          top: 20,
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Today's weight", style: T.sectionTitle),
            const SizedBox(height: 4),
            const Text(
              'Weigh yourself at the same time each morning.',
              style: T.body,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                hintText: "Today's weight (kg)",
                filled: true,
                fillColor: T.neutral,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            BlackButton(
              label: 'Log',
              onTap: () async {
                if (await _logWeight(controller.text)) {
                  if (sheetContext.mounted) Navigator.pop(sheetContext);
                } else if (sheetContext.mounted) {
                  ScaffoldMessenger.of(sheetContext).showSnackBar(
                    const SnackBar(content: Text('Enter a weight in kg.')),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
    controller.dispose();
  }

  /// Validates + logs a weight. Returns false when the text is not a
  /// usable weight. Shared by the log section and the bottom sheet.
  Future<bool> _logWeight(String text) async {
    final value = double.tryParse(text.trim());
    if (value == null || value < 30 || value > 300) return false;
    await widget.store.logWeight(value);
    if (mounted) setState(() {});
    return true;
  }

  Widget _streakCard() {
    final store = widget.store;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: T.pink,
        borderRadius: BorderRadius.circular(T.radiusBig),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${store.streak}',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: T.ink,
            ),
          ),
          const Text('day streak', style: TextStyle(fontSize: 14)),
          const SizedBox(height: 8),
          Text(
            '${store.finishedCount} / 30 days done',
            style: const TextStyle(fontSize: 14, color: T.muted),
          ),
          const Spacer(),
          const Align(
            alignment: Alignment.bottomRight,
            child: Icon(
              Icons.local_fire_department,
              size: 40,
              color: Color(0xFFF472B6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _testForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: T.neutral,
        borderRadius: BorderRadius.circular(T.radiusBig),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(child: SizedBox()),
              _testHeader('Day 1'),
              const SizedBox(width: 8),
              _testHeader('Day 29'),
            ],
          ),
          const SizedBox(height: 8),
          for (final (key, label) in _fields) ...[
            Row(
              children: [
                Expanded(
                  child: Text(label, style: const TextStyle(fontSize: 13)),
                ),
                _testField(_day1[key]!),
                const SizedBox(width: 8),
                _testField(_day29[key]!),
              ],
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 8),
          BlackButton(
            label: 'Save test results',
            icon: Icons.save_outlined,
            onTap: _saveTests,
          ),
        ],
      ),
    );
  }

  Widget _testHeader(String label) {
    return SizedBox(
      width: 64,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _testField(TextEditingController controller) {
    return SizedBox(
      width: 64,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Future<void> _saveTests() async {
    Map<String, num>? read(Map<String, TextEditingController> map) {
      final out = <String, num>{};
      for (final (key, _) in _fields) {
        final text = map[key]!.text.trim();
        if (text.isEmpty) continue;
        final value = num.tryParse(text);
        if (value == null) return null;
        out[key] = value;
      }
      return out.isEmpty ? null : out;
    }

    final d1 = read(_day1);
    final d29 = read(_day29);
    if (d1 == null && d29 == null && _day1.values.any((c) => c.text.isNotEmpty)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Numbers only, please.')),
        );
      }
      return;
    }
    if (d1 != null) await widget.store.saveTest('day1', d1);
    if (d29 != null) await widget.store.saveTest('day29', d29);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Test results saved.')),
      );
      setState(() {});
    }
  }

  Widget _comparison(
    Map<String, dynamic> day1,
    Map<String, dynamic> day29,
  ) {
    String row(String label, String key, String unit) {
      final a = day1[key];
      final b = day29[key];
      return '$label: $a → $b $unit';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: T.lime,
        borderRadius: BorderRadius.circular(T.radiusBig),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Day 1 → Day 29',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: T.limeDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(row('Push-ups', 'pushups', ''), style: _comparisonStyle),
          Text(row('Squats in 60 s', 'squats60s', ''), style: _comparisonStyle),
          Text(row('Plank', 'plankSec', 's'), style: _comparisonStyle),
          Text(row('Waist', 'waistCm', 'cm'), style: _comparisonStyle),
        ],
      ),
    );
  }

  static const _comparisonStyle = TextStyle(
    fontSize: 14,
    color: T.limeDark,
    height: 1.6,
  );

  Widget _weightLog() {
    final log = widget.store.weightLog;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _weightController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  hintText: 'Today\'s weight (kg)',
                  filled: true,
                  fillColor: T.neutral,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            BlackButton(
              label: 'Log',
              onTap: () async {
                if (await _logWeight(_weightController.text)) {
                  _weightController.clear();
                } else if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter a weight in kg.')),
                  );
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (log.isEmpty)
          const Text(
            'No weights logged yet. Weigh yourself at the same time each morning.',
            style: T.body,
          )
        else
          ...log.reversed.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: T.neutral,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Text(
                      entry.$1,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${entry.$2.toStringAsFixed(1)} kg',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset program?'),
        content: const Text(
          'This deletes every tick, water, meal and test saved on this phone. You will start again from Day 1.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.store.reset();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Program reset.')),
        );
      }
    }
  }
}
