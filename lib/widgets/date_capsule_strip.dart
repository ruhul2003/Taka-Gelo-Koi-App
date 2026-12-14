import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../state/finance_controller.dart';

/// Vertical rounded capsule selector inspired by the bottom-right date strip
/// in the reference UI (15 AUG, 14, 13, 12, 11).
class DateCapsuleStrip extends StatefulWidget {
  const DateCapsuleStrip({
    super.key,
    required this.buckets,
    required this.currencySymbol,
    required this.isBengali,
  });

  final List<DailyCashflowBucket> buckets;
  final String currencySymbol;
  final bool isBengali;

  @override
  State<DateCapsuleStrip> createState() => _DateCapsuleStripState();
}

class _DateCapsuleStripState extends State<DateCapsuleStrip> {
  int _selectedIndex = 0;

  static const _monthsEn = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];

  @override
  Widget build(BuildContext context) {
    final recent = widget.buckets.length > 5
        ? widget.buckets.sublist(widget.buckets.length - 5)
        : widget.buckets;

    if (recent.isEmpty) return const SizedBox.shrink();
    final safeIndex = _selectedIndex.clamp(0, recent.length - 1);

    return Column(
      children: [
        Row(
          children: List.generate(recent.length, (i) {
            // Show newest on the left like 15, 14, 13, 12, 11
            final bucket = recent[recent.length - 1 - i];
            final selected = i == safeIndex;
            final month = _monthsEn[bucket.date.month - 1];

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedIndex = i);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 92,
                    decoration: BoxDecoration(
                      gradient: selected
                          ? const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.sageAqua,
                                AppColors.paleMist,
                              ],
                            )
                          : null,
                      color: selected ? null : Colors.white.withAlpha(14),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: selected
                            ? AppColors.iceWhite.withAlpha(180)
                            : Colors.white.withAlpha(20),
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: AppColors.sageAqua.withAlpha(85),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                              BoxShadow(
                                color: Colors.black.withAlpha(75),
                                blurRadius: 12,
                                offset: const Offset(0, 5),
                              ),
                            ]
                          : [
                              BoxShadow(
                                color: Colors.black.withAlpha(55),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${bucket.date.day}',
                          style: TextStyle(
                            color: selected
                                ? AppColors.lightText
                                : Colors.white.withAlpha(185),
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          selected ? month : (bucket.expense > 0 ? '•' : ''),
                          style: TextStyle(
                            color: selected
                                ? AppColors.slateTeal
                                : AppColors.blushPink,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 12),
        Builder(
          builder: (_) {
            final shown = recent[recent.length - 1 - safeIndex];
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${shown.date.day} ${_monthsEn[shown.date.month - 1]}',
                  style: TextStyle(
                    color: Colors.white.withAlpha(170),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                    children: [
                      TextSpan(
                        text:
                            '+${AppFormatters.formatCurrency(shown.income, symbol: widget.currencySymbol)}',
                        style: TextStyle(
                          color: shown.expense > shown.income
                              ? Colors.white.withAlpha(175)
                              : Colors.white,
                          fontSize: shown.income > shown.expense ? 13.5 : 12,
                          fontWeight: shown.income > shown.expense
                              ? FontWeight.w900
                              : (shown.expense > shown.income
                                  ? FontWeight.w500
                                  : FontWeight.w700),
                        ),
                      ),
                      TextSpan(
                        text: '  ·  ',
                        style: TextStyle(
                          color: Colors.white.withAlpha(140),
                          fontSize: 12,
                        ),
                      ),
                      TextSpan(
                        text:
                            '-${AppFormatters.formatCurrency(shown.expense, symbol: widget.currencySymbol)}',
                        style: TextStyle(
                          color: shown.income > shown.expense
                              ? Colors.white.withAlpha(175)
                              : Colors.white,
                          fontSize: shown.expense > shown.income ? 13.5 : 12,
                          fontWeight: shown.expense > shown.income
                              ? FontWeight.w900
                              : (shown.income > shown.expense
                                  ? FontWeight.w500
                                  : FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
