// Parent Results list (P-09) and Exam detail (P-10).
//
// Figma governs copy and data (docs/spec-parent.md §6). The trend card
// always shows (Figma), with the 4-point polyline 68 / 74 / 78 / 82 in
// Figma indigo #434ED8. Only the Half Yearly exam has subject-wise
// marks in the design; the other two exams show their summary and an
// honest note instead of invented marks.
import 'package:flutter/material.dart';

import '../shared.dart';

/// One exam row. The Figma detail (P-10) is specified for the Half Yearly
/// exam only, so [subjects] is empty for the other exams — the detail
/// screen then shows the summary and a note, and no marks are invented.
class ExamResult {
  const ExamResult({
    required this.name,
    required this.meta,
    required this.score,
    required this.delta,
    required this.total,
    required this.subjects,
  });

  /// Row / detail title, e.g. 'Half Yearly Exam'.
  final String name;

  /// Row meta line, e.g. 'Half Yearly · 20 Oct 2026'. The same string is
  /// shown as the detail subtitle (Figma orders it '20 Oct 2026 ·
  /// Half Yearly' there; the content is identical).
  final String meta;

  /// Score badge / summary value, e.g. '82%'.
  final String score;

  /// Change vs the first trend point (Unit Test 1, 68), e.g. '+14.0 pts'.
  final String delta;

  /// Summary line, e.g. '493 of 600 marks · Grade A'. For exams without
  /// a totals breakdown in the design this is the score + grade, e.g.
  /// '78% · Grade B'.
  final String total;

  /// Subject-wise marks. Each entry is (subject name, marks out of 100,
  /// grade). Grades use the app's simple scale: 80+ A, 70–79 B — the
  /// design only states the overall 'Grade A' for 82%.
  final List<({String name, int marks, String grade})> subjects;
}

/// The three exam rows from spec §6.1, verbatim.
const List<ExamResult> _exams = [
  ExamResult(
    name: 'Half Yearly Exam',
    meta: 'Half Yearly · 20 Oct 2026',
    score: '82%',
    delta: '+14.0 pts',
    total: '493 of 600 marks · Grade A',
    subjects: [
      (name: 'Mathematics', marks: 88, grade: 'A'),
      (name: 'Science', marks: 85, grade: 'A'),
      (name: 'Computer Science', marks: 84, grade: 'A'),
      (name: 'Social Science', marks: 81, grade: 'A'),
      (name: 'English', marks: 79, grade: 'B'),
      (name: 'Hindi', marks: 76, grade: 'B'),
    ],
  ),
  ExamResult(
    name: 'Unit Test 2',
    meta: 'Unit test · 22 Sep 2026',
    score: '78%',
    delta: '+10.0 pts',
    total: '78% · Grade B',
    subjects: [],
  ),
  ExamResult(
    name: 'Mid-Term Exam',
    meta: 'Mid-term · 18 Aug 2026',
    score: '74%',
    delta: '+6.0 pts',
    total: '74% · Grade B',
    subjects: [],
  ),
];

/// Small rounded pill (12 Semi Bold), as in the Figma `pillA` style.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}

/// P-09 · Parent — Results. Trend card + three exam rows; tapping a row
/// pushes [ExamDetailScreen] with that exam.
class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(title: const Text('Results')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Riya Singh · Class 8 • Section A',
              style: TextStyle(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            _trendCard(),
            const SizedBox(height: 16),
            for (final exam in _exams) _examCard(context, exam),
          ],
        ),
      ),
    );
  }

  Widget _trendCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Performance trend',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text(
                '82%',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(width: 12),
              const _Pill(
                label: '+14.0 pts',
                background: AppColors.sageSoft,
                foreground: AppColors.sageDark,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'latest · Half Yearly',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _TrendChart(values: [68, 74, 78, 82]),
          const SizedBox(height: 6),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Unit Test 1',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              Text(
                'Half Yearly',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _examCard(BuildContext context, ExamResult exam) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ExamDetailScreen(exam: exam),
            ),
          ),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.blueSoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    exam.score,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.blue,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exam.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        exam.meta,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        '6 subjects',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The 4-point trend polyline (Unit Test 1 68, Mid-Term 74, Unit Test 2
/// 78, Half Yearly 82), drawn in Figma indigo #434ED8 with a white-centred
/// dot on each point.
class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.values});

  final List<int> values;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(double.infinity, 88),
      painter: _TrendChartPainter(values),
    );
  }
}

class _TrendChartPainter extends CustomPainter {
  _TrendChartPainter(this.values);

  final List<int> values;

  static const _lineColor = Color(0xFF434ED8);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final minValue = values.reduce((a, b) => a < b ? a : b).toDouble();
    final maxValue = values.reduce((a, b) => a > b ? a : b).toDouble();
    final range = maxValue - minValue == 0 ? 1.0 : maxValue - minValue;
    const padX = 10.0;
    const padY = 10.0;
    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? size.width / 2
          : padX + i * (size.width - padX * 2) / (values.length - 1);
      final y =
          padY +
          (1 - (values[i] - minValue) / range) * (size.height - padY * 2);
      points.add(Offset(x, y));
    }
    final linePaint = Paint()
      ..color = _lineColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(path, linePaint);
    for (final point in points) {
      canvas.drawCircle(point, 5, Paint()..color = _lineColor);
      canvas.drawCircle(point, 2.5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendChartPainter oldDelegate) =>
      oldDelegate.values != values;
}

/// P-10 · Parent — Exam detail. Summary card + one row per subject with
/// its grade pill, marks and progress bar. Exams without subject data
/// show the summary and a note instead of invented marks.
class ExamDetailScreen extends StatelessWidget {
  const ExamDetailScreen({super.key, required this.exam});

  final ExamResult exam;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(title: Text(exam.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              exam.meta,
              style: const TextStyle(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Average score',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        exam.score,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(width: 12),
                      _Pill(
                        label: exam.delta,
                        background: AppColors.sageSoft,
                        foreground: AppColors.sageDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    exam.total,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (exam.subjects.isEmpty)
              const Text(
                'Subject-wise marks are not listed for this exam.',
                style: TextStyle(fontSize: 14, color: AppColors.muted),
              )
            else
              for (final subject in exam.subjects) _subjectRow(subject),
          ],
        ),
      ),
    );
  }

  Widget _subjectRow(({String name, int marks, String grade}) subject) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    subject.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                _Pill(
                  label: 'Grade ${subject.grade}',
                  background: AppColors.blueSoft,
                  foreground: AppColors.blue,
                ),
                const SizedBox(width: 12),
                Text(
                  '${subject.marks} / 100',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 6,
                color: AppColors.line,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: subject.marks / 100,
                    child: Container(color: AppColors.blue),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
