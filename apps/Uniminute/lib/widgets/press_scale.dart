import 'package:flutter/material.dart';

/// Press scale 0.97 — the shared press feedback for buttons across
/// the app (Product detail first; later screens reuse it).
///
/// Transform/opacity only, user-initiated, <300ms: the scale animates
/// over 150ms on press down and springs back on release. When
/// [MediaQuery.accessibleNavigation] is set, the scale is skipped
/// entirely (a plain tap target) so reduced-motion users get no
/// transform animation.
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.97,
  });

  final Widget child;
  final VoidCallback? onTap;

  /// Pressed scale; 0.97 per the Product detail brief.
  final double scale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.of(context).accessibleNavigation;
    final scale = reduced || !_pressed ? 1.0 : widget.scale;
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) {
        if (widget.onTap == null || reduced) return;
        setState(() => _pressed = true);
      },
      onTapUp: (_) {
        if (_pressed) setState(() => _pressed = false);
      },
      onTapCancel: () {
        if (_pressed) setState(() => _pressed = false);
      },
      child: AnimatedScale(
        scale: scale,
        duration: reduced
            ? Duration.zero
            : const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
