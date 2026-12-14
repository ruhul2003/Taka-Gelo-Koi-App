import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Vector rendering of the Taka Gelo Koi wallet + Taka (৳) + wave emblem.
class TakaWalletLogo extends StatelessWidget {
  const TakaWalletLogo({
    super.key,
    this.size = 38,
    this.showBackground = true,
  });

  final double size;
  final bool showBackground;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.26;
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: showBackground ? AppColors.midnightTop : Colors.transparent,
          borderRadius: BorderRadius.circular(radius),
          border: showBackground
              ? Border.all(
                  color: AppColors.sageAqua.withAlpha(115),
                  width: 1,
                )
              : null,
          boxShadow: showBackground
              ? [
                  BoxShadow(
                    color: AppColors.midnightTop.withAlpha(55),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: CustomPaint(
          painter: _TakaWalletLogoPainter(),
        ),
      ),
    );
  }
}

class _TakaWalletLogoPainter extends CustomPainter {
  static const Color _bgColor = AppColors.midnightTop;
  static const Color _walletColor = AppColors.iceWhite;
  static const Color _accentColor = AppColors.sageAqua;

  @override
  void paint(Canvas canvas, Size size) {
    final u = math.min(size.width, size.height) / 100.0;
    canvas.save();
    canvas.scale(u, u);

    final walletPaint = Paint()..color = _walletColor;
    final accentPaint = Paint()..color = _accentColor;

    // 1. Tucked slate-indigo card peeking out behind top slot
    canvas.save();
    canvas.translate(50, 32);
    canvas.rotate(-15 * math.pi / 180);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-18, -13, 36, 22),
        const Radius.circular(3.5),
      ),
      accentPaint,
    );
    canvas.restore();

    // 2. Top spine C-turn & right rim hook
    final spinePaint = Paint()
      ..color = _walletColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final leftSpine = Path()
      ..moveTo(35, 25.5)
      ..lineTo(24.5, 25.5)
      ..arcTo(
        const Rect.fromLTWH(19.9, 25.5, 9.2, 9.2),
        -math.pi / 2,
        -math.pi,
        false,
      );
    canvas.drawPath(leftSpine, spinePaint);

    final rightHook = Path()
      ..moveTo(69.5, 25.5)
      ..lineTo(73.8, 25.5)
      ..arcTo(
        const Rect.fromLTWH(69.5, 25.5, 8.6, 8.6),
        -math.pi / 2,
        math.pi / 2,
        false,
      )
      ..lineTo(78.1, 39.5);
    canvas.drawPath(rightHook, spinePaint);

    // 3. Main wallet rounded body
    final bodyRRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(18, 33.5, 62, 46.5),
      const Radius.circular(7.5),
    );
    canvas.drawRRect(bodyRRect, walletPaint);
    canvas.drawRect(const Rect.fromLTWH(18, 30.6, 4.5, 9.0), walletPaint);

    // 4. Wave ribbon clipped cleanly inside wallet body
    canvas.save();
    canvas.clipRRect(bodyRRect);
    final wavePath = Path()
      ..moveTo(16, 65)
      ..cubicTo(34, 56, 56, 72, 82, 57)
      ..lineTo(82, 66)
      ..cubicTo(56, 81, 34, 65, 16, 74)
      ..close();
    canvas.drawPath(wavePath, accentPaint);
    canvas.restore();

    // 5. Taka symbol (৳)
    final tp = TextPainter(
      text: const TextSpan(
        text: '৳',
        style: TextStyle(
          color: _bgColor,
          fontSize: 27,
          fontWeight: FontWeight.w800,
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(49 - tp.width / 2, 49.5 - tp.height / 2),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
