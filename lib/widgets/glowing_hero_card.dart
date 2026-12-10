import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/finance_mode.dart';

/// Glowing Midnight-Indigo hero mode card displaying the user's Current Balance,
/// period income/expense totals, budget progress, and quick mode peek switchers.
class GlowingHeroCard extends StatelessWidget {
  const GlowingHeroCard({
    super.key,
    required this.activeMode,
    required this.currentBalance,
    required this.overallBalance,
    required this.income,
    required this.expense,
    required this.budgetLimit,
    required this.monthlySpent,
    required this.entryCount,
    required this.currencySymbol,
    required this.strings,
    required this.onModeSelected,
  });

  final FinanceMode activeMode;
  final double currentBalance;
  final double overallBalance;
  final double income;
  final double expense;
  final double budgetLimit;
  final double monthlySpent;
  final int entryCount;
  final String currencySymbol;
  final AppStrings strings;
  final ValueChanged<FinanceMode> onModeSelected;

  IconData _iconFor(FinanceMode mode) {
    switch (mode) {
      case FinanceMode.daily:
        return Icons.account_balance_wallet_rounded;
      case FinanceMode.business:
        return Icons.storefront_rounded;
      case FinanceMode.study:
        return Icons.school_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ratio = budgetLimit > 0
        ? (monthlySpent / budgetLimit).clamp(0.0, 1.0)
        : 0.0;
    final nextModes = FinanceMode.values
        .where((m) => m != activeMode)
        .toList(growable: false);
    final peekMode = nextModes.first;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Main glowing Current Balance card
          Expanded(
            flex: 5,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF21284D),
                    Color(0xFF151A36),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.indigoGlow.withAlpha(155),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.indigoGlow.withAlpha(55),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.indigoGlow,
                              Color(0xFF8B5CF6),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.indigoGlow.withAlpha(110),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          _iconFor(activeMode),
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.currentBalance,
                              style: TextStyle(
                                color: Colors.white.withAlpha(175),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${strings.modeLabel(activeMode)} · $entryCount ${strings.entryCount.toLowerCase()}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withAlpha(135),
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Prominent Current Balance value
                  Text(
                    AppFormatters.formatCurrency(
                      currentBalance,
                      symbol: currencySymbol,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: currentBalance < 0
                          ? const Color(0xFFFCA5A5)
                          : Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Income / Expense + All Modes summary line
                  Row(
                    children: [
                      Text(
                        '+${AppFormatters.formatNumber(income)}',
                        style: const TextStyle(
                          color: Color(0xFF6EE7B7),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        '  ·  ',
                        style: TextStyle(color: Colors.white.withAlpha(100)),
                      ),
                      Text(
                        '-${AppFormatters.formatNumber(expense)}',
                        style: const TextStyle(
                          color: Color(0xFFFCA5A5),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const Spacer(),
                      Flexible(
                        child: Text(
                          '${strings.allModesBalance}: ${AppFormatters.formatCurrency(overallBalance, symbol: currencySymbol)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withAlpha(145),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Glowing budget progress bar
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(24),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: ratio.clamp(0.06, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: ratio >= 0.9
                                ? [AppColors.expense, AppColors.warning]
                                : [
                                    AppColors.indigoGlow,
                                    const Color(0xFF38BDF8),
                                  ],
                          ),
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.indigoGlow.withAlpha(160),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Peek switcher column for the other 2 modes
          Expanded(
            flex: 2,
            child: Column(
              children: nextModes.map((mode) {
                final isFirst = mode == peekMode;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: isFirst ? 8 : 0),
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onModeSelected(mode);
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A203E).withAlpha(220),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withAlpha(24),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _iconFor(mode),
                              size: 18,
                              color: AppColors.indigoLight,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              strings.modeLabel(mode),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withAlpha(210),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
