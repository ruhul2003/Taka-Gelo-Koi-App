import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Pronounced, flowing S-curve wave divider transitioning between dark
/// slate-teal and ice-mist panels.
class WaveDividerPainter extends CustomPainter {
  const WaveDividerPainter({
    required this.bottomColor,
    required this.highlightColor,
    this.dropDownward = true,
  });

  final Color bottomColor;
  final Color highlightColor;
  final bool dropDownward;

  Path _buildCurve(Size size) {
    final path = Path();
    if (dropDownward) {
      path.moveTo(0, size.height * 0.28);
      path.cubicTo(
        size.width * 0.24,
        size.height * 0.98,
        size.width * 0.56,
        size.height * 0.02,
        size.width,
        size.height * 0.66,
      );
    } else {
      path.moveTo(0, size.height * 0.22);
      path.cubicTo(
        size.width * 0.30,
        size.height * 0.94,
        size.width * 0.68,
        size.height * 0.04,
        size.width,
        size.height * 0.72,
      );
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final curve = _buildCurve(size);
    final fill = Path.from(curve)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(fill, Paint()..color = bottomColor);
    canvas.drawPath(
      curve,
      Paint()
        ..color = highlightColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant WaveDividerPainter oldDelegate) {
    return oldDelegate.bottomColor != bottomColor ||
        oldDelegate.highlightColor != highlightColor ||
        oldDelegate.dropDownward != dropDownward;
  }
}

class WaveTransition extends StatelessWidget {
  const WaveTransition({
    super.key,
    required this.bottomColor,
    this.height = 60,
    this.dropDownward = true,
  });

  final Color bottomColor;
  final double height;
  final bool dropDownward;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: WaveDividerPainter(
          bottomColor: bottomColor,
          highlightColor: isDark
              ? AppColors.darkBorder
              : AppColors.paleMist,
          dropDownward: dropDownward,
        ),
      ),
    );
  }
}
