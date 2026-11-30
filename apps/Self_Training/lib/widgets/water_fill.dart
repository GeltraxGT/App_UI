import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Animated water inside a card: blue liquid fills from the bottom to
/// [level] (0..1), with two waves drifting left and right like a river.
/// The level change itself eases in over ~1.2 s, so each +250 ml tap
/// visibly pours in.
class WaterFill extends StatefulWidget {
  const WaterFill({super.key, required this.level});

  final double level;

  @override
  State<WaterFill> createState() => _WaterFillState();
}

class _WaterFillState extends State<WaterFill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  // Waves loop forever, except with Reduce Motion on, and under
  // `flutter test` (a looping animation never lets pumpAndSettle finish).
  static final bool _inTest = Platform.environment.containsKey('FLUTTER_TEST');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = _inTest || MediaQuery.disableAnimationsOf(context);
    if (still) {
      _wave.stop();
    } else if (!_wave.isAnimating) {
      _wave.repeat();
    }
  }

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ponytail: a sliver of water even at 0 ml so the card shows motion.
    final target = widget.level.clamp(0.0, 1.0) * 0.92 + 0.06;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: target),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (context, level, _) => AnimatedBuilder(
        animation: _wave,
        builder: (context, _) => CustomPaint(
          painter: _WavePainter(level: level, phase: _wave.value),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter({required this.level, required this.phase});

  final double level;
  final double phase; // 0..1, loops

  @override
  void paint(Canvas canvas, Size size) {
    final top = size.height * (1 - level);
    final t = phase * 2 * math.pi;
    // Back wave: lighter, slower, moves the other way.
    _wave(canvas, size, top - 4, 7, 1.2, -t, const Color(0x5560A5FA));
    // Front wave.
    _wave(canvas, size, top, 9, 1.6, t, const Color(0x803B82F6));
  }

  void _wave(
    Canvas canvas,
    Size size,
    double baseY,
    double amp,
    double cycles,
    double shift,
    Color color,
  ) {
    double yAt(double x) =>
        baseY + amp * math.sin(cycles * 2 * math.pi * x / size.width + shift);
    final path = Path()..moveTo(0, size.height);
    for (double x = 0; x < size.width; x += 4) {
      path.lineTo(x, yAt(x));
    }
    path.lineTo(size.width, yAt(size.width)); // close the right edge
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color, Color.lerp(color, const Color(0xFF1D4ED8), 0.5)!],
        ).createShader(Rect.fromLTWH(0, baseY, size.width, size.height)),
    );
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.level != level || old.phase != phase;
}
