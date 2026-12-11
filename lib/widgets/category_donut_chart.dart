import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../state/finance_controller.dart';

class CategoryDonutChart extends StatelessWidget {
  const CategoryDonutChart({
    super.key,
    required this.items,
    required this.currencySymbol,
    required this.isBengali,
    required this.emptyText,
  });

  final List<CategorySummary> items;
  final String currencySymbol;
  final bool isBengali;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Center(
          child: Text(
            emptyText,
            style: TextStyle(
              fontSize: 13,
              color: scheme.onSurface.withAlpha(150),
            ),
          ),
        ),
      );
    }

    final total = items.fold(0.0, (sum, e) => sum + e.total);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = [
      AppColors.slateTeal,
      AppColors.sageAqua,
      const Color(0xFF0284C7),
      const Color(0xFF64748B),
      isDark ? const Color(0xFF475569) : AppColors.paleMist,
    ];
    Color toneAt(int index) => palette[index % palette.length];

    return Column(
      children: [
        Row(
          children: [
            SizedBox(
              width: 132,
              height: 132,
              child: CustomPaint(
                painter: _DonutPainter(
                  items: items,
                  palette: palette,
                  trackColor: scheme.surfaceContainerHighest,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isBengali ? 'মোট ব্যয়' : 'Total',
                        style: TextStyle(
                          fontSize: 11,
                          color: scheme.onSurface.withAlpha(155),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppFormatters.formatCurrency(
                          total,
                          symbol: currencySymbol,
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                children: items.take(5).toList().asMap().entries.map((mapEntry) {
                  final entry = mapEntry.value;
                  final tone = toneAt(mapEntry.key);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: tone,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            entry.category.localizedName(isBengali),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${entry.percentage.round()}%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface.withAlpha(175),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const Divider(),
        const SizedBox(height: 10),
        ...items.asMap().entries.map((mapEntry) {
          final entry = mapEntry.value;
          final tone = toneAt(mapEntry.key);
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(entry.category.icon, size: 16, color: tone),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        entry.category.localizedName(isBengali),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      AppFormatters.formatCurrency(
                        entry.total,
                        symbol: currencySymbol,
                      ),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: (entry.percentage / 100).clamp(0.0, 1.0),
                    minHeight: 5,
                    backgroundColor: scheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(tone),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.items,
    required this.palette,
    required this.trackColor,
  });

  final List<CategorySummary> items;
  final List<Color> palette;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 10;
    const strokeWidth = 15.0;

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, trackPaint);

    var startAngle = -math.pi / 2;
    const gap = 0.04;
    final rect = Rect.fromCircle(center: center, radius: radius);

    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final sweep = (item.percentage / 100) * math.pi * 2;
      if (sweep <= 0.01) continue;
      final effectiveSweep = math.max(0.02, sweep - (items.length > 1 ? gap : 0));

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = palette[i % palette.length];

      canvas.drawArc(rect, startAngle, effectiveSweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.items != items || oldDelegate.trackColor != trackColor;
  }
}
