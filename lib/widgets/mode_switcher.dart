import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n/app_strings.dart';
import '../models/finance_mode.dart';

class ModeSwitcher extends StatelessWidget {
  const ModeSwitcher({
    super.key,
    required this.activeMode,
    required this.strings,
    required this.onSelected,
  });

  final FinanceMode activeMode;
  final AppStrings strings;
  final ValueChanged<FinanceMode> onSelected;

  IconData _iconFor(FinanceMode mode) {
    switch (mode) {
      case FinanceMode.daily:
        return Icons.calendar_today_outlined;
      case FinanceMode.business:
        return Icons.storefront_outlined;
      case FinanceMode.study:
        return Icons.school_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outline),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withAlpha(85)
                : Colors.black.withAlpha(16),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: FinanceMode.values.map((mode) {
          final selected = mode == activeMode;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                if (!selected) {
                  HapticFeedback.selectionClick();
                  onSelected(mode);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
                decoration: BoxDecoration(
                  color: selected ? scheme.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: scheme.primary.withAlpha(90),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _iconFor(mode),
                      size: 15,
                      color: selected
                          ? scheme.onPrimary
                          : scheme.onSurface.withAlpha(170),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        strings.modeLabel(mode),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w500,
                          color: selected
                              ? scheme.onPrimary
                              : scheme.onSurface.withAlpha(185),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
