import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../state/finance_controller.dart';

class CashflowBarChart extends StatelessWidget {
  const CashflowBarChart({
    super.key,
    required this.buckets,
    required this.incomeLabel,
    required this.expenseLabel,
    this.incomeColor = AppColors.income,
    this.expenseColor = AppColors.expense,
  });

  final List<DailyCashflowBucket> buckets;
  final String incomeLabel;
  final String expenseLabel;
  final Color incomeColor;
  final Color expenseColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _LegendDot(color: incomeColor, label: incomeLabel),
            const SizedBox(width: 16),
            _LegendDot(color: expenseColor, label: expenseLabel),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 148,
          width: double.infinity,
          child: CustomPaint(
            painter: _BarChartPainter(
              buckets: buckets,
              gridColor: scheme.outline,
              labelColor: scheme.onSurface.withAlpha(155),
              incomeColor: incomeColor,
              expenseColor: expenseColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _BarChartPainter extends CustomPainter {
  const _BarChartPainter({
    required this.buckets,
    required this.gridColor,
    required this.labelColor,
    required this.incomeColor,
    required this.expenseColor,
  });

  final List<DailyCashflowBucket> buckets;
  final Color gridColor;
  final Color labelColor;
  final Color incomeColor;
  final Color expenseColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (buckets.isEmpty) return;

    const bottomLabelSpace = 22.0;
    final chartHeight = size.height - bottomLabelSpace;

    var maxVal = 0.0;
    for (final b in buckets) {
      maxVal = math.max(maxVal, math.max(b.income, b.expense));
    }
    if (maxVal <= 0) maxVal = 1.0;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (var i = 0; i <= 2; i++) {
      final y = chartHeight * (i / 2);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final slotWidth = size.width / buckets.length;
    final barWidth = math.min(11.0, slotWidth * 0.28);

    final incomePaint = Paint()..color = incomeColor;
    final expensePaint = Paint()..color = expenseColor;

    for (var i = 0; i < buckets.length; i++) {
      final bucket = buckets[i];
      final centerX = slotWidth * i + slotWidth / 2;

      final incH = (bucket.income / maxVal) * (chartHeight - 8);
      final expH = (bucket.expense / maxVal) * (chartHeight - 8);

      if (incH > 0) {
        final rect = RRect.fromRectAndCorners(
          Rect.fromLTWH(
            centerX - barWidth - 1.5,
            chartHeight - incH,
            barWidth,
            math.max(4, incH),
          ),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        );
        canvas.drawRRect(rect, incomePaint);
      }

      if (expH > 0) {
        final rect = RRect.fromRectAndCorners(
          Rect.fromLTWH(
            centerX + 1.5,
            chartHeight - expH,
            barWidth,
            math.max(4, expH),
          ),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        );
        canvas.drawRRect(rect, expensePaint);
      }

      final tp = TextPainter(
        text: TextSpan(
          text: AppFormatters.formatShortDay(bucket.date),
          style: TextStyle(color: labelColor, fontSize: 10.5),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(centerX - tp.width / 2, chartHeight + 6),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) {
    return oldDelegate.buckets != buckets ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.incomeColor != incomeColor ||
        oldDelegate.expenseColor != expenseColor;
  }
}
