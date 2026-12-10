import 'package:flutter/material.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import 'minimal_card.dart';

class BudgetProgressCard extends StatelessWidget {
  const BudgetProgressCard({
    super.key,
    required this.spent,
    required this.limit,
    required this.currencySymbol,
    required this.strings,
    required this.onEditBudget,
  });

  final double spent;
  final double limit;
  final String currencySymbol;
  final AppStrings strings;
  final VoidCallback onEditBudget;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final safeLimit = limit > 0 ? limit : 1.0;
    final ratio = (spent / safeLimit).clamp(0.0, 1.0);
    final isOver = limit > 0 && spent > limit;
    final isNear = !isOver && ratio >= 0.8;

    final barColor = isOver
        ? AppColors.expense
        : (isNear ? AppColors.warning : scheme.primary);

    final remaining = limit - spent;
    final statusLabel = isOver
        ? '${strings.budgetExceeded}: ${AppFormatters.formatCurrency(remaining.abs(), symbol: currencySymbol)}'
        : '${strings.budgetRemaining}: ${AppFormatters.formatCurrency(remaining, symbol: currencySymbol)}';

    return MinimalCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.track_changes_outlined, size: 18, color: barColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  strings.monthlyBudgetTitle,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: onEditBudget,
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  strings.editBudget,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: scheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${AppFormatters.formatCurrency(spent, symbol: currencySymbol)} / ${AppFormatters.formatCurrency(limit, symbol: currencySymbol)}',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface.withAlpha(205),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                statusLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isOver
                      ? AppColors.expense
                      : (isNear ? AppColors.warning : AppColors.income),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
