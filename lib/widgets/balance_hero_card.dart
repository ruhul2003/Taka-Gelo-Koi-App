import 'package:flutter/material.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/finance_mode.dart';
import 'minimal_card.dart';

class BalanceHeroCard extends StatelessWidget {
  const BalanceHeroCard({
    super.key,
    required this.mode,
    required this.balance,
    required this.income,
    required this.expense,
    required this.currencySymbol,
    required this.strings,
    this.secondaryBadgeText,
    this.secondaryBadgePositive = true,
  });

  final FinanceMode mode;
  final double balance;
  final double income;
  final double expense;
  final String currencySymbol;
  final AppStrings strings;
  final String? secondaryBadgeText;
  final bool secondaryBadgePositive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isBusiness = mode == FinanceMode.business;
    final headlineLabel =
        isBusiness ? strings.netProfitLoss : strings.remainingBalance;
    final incomeLabel = isBusiness ? strings.totalSales : strings.totalIncome;
    final expenseLabel =
        isBusiness ? strings.operatingExpenses : strings.totalExpense;

    final badgeColor =
        secondaryBadgePositive ? AppColors.income : AppColors.expense;

    return MinimalCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                headlineLabel,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: scheme.onSurface.withAlpha(165),
                ),
              ),
              const Spacer(),
              if (secondaryBadgeText != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeColor.withAlpha(26),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: badgeColor.withAlpha(70)),
                  ),
                  child: Text(
                    secondaryBadgeText!,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: badgeColor,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            AppFormatters.formatCurrency(balance, symbol: currencySymbol),
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.8,
              color: balance < 0 ? AppColors.expense : scheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    icon: Icons.arrow_downward_rounded,
                    iconColor: AppColors.income,
                    label: incomeLabel,
                    amount: AppFormatters.formatCurrency(
                      income,
                      symbol: currencySymbol,
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: 34,
                  color: scheme.outline,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: _MetricTile(
                      icon: Icons.arrow_upward_rounded,
                      iconColor: AppColors.expense,
                      label: expenseLabel,
                      amount: AppFormatters.formatCurrency(
                        expense,
                        symbol: currencySymbol,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.amount,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: iconColor.withAlpha(28),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 16, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  color: scheme.onSurface.withAlpha(155),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                amount,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
