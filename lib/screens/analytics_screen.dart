import 'package:flutter/material.dart';

import '../core/l10n/app_strings.dart';
import '../core/utils/formatters.dart';
import '../models/finance_mode.dart';
import '../state/finance_controller.dart';
import '../widgets/cashflow_bar_chart.dart';
import '../widgets/category_donut_chart.dart';
import '../widgets/minimal_card.dart';
import '../widgets/mode_switcher.dart';
import '../widgets/study_split_card.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({
    super.key,
    required this.controller,
  });

  final FinanceController controller;

  @override
  Widget build(BuildContext context) {
    final settings = controller.settings;
    final isBn = settings.isBengali;
    final strings = AppStrings(isBn);
    final mode = controller.activeMode;

    final breakdown = controller.expenseCategoryBreakdown();
    final topCategory = breakdown.isNotEmpty
        ? breakdown.first.category.localizedName(isBn)
        : '—';
    final avgDaily = controller.averageDailyExpense();
    final txCount = controller.transactionsForMode().length;
    final rate = mode == FinanceMode.business
        ? controller.profitMarginPercent()
        : controller.savingsRatePercent();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
        children: [
          Text(
            strings.navAnalytics,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 12),
          ModeSwitcher(
            activeMode: mode,
            strings: strings,
            onSelected: controller.setActiveMode,
          ),
          const SizedBox(height: 14),

          // Key Insights 2x2 Grid
          Row(
            children: [
              Expanded(
                child: _InsightCard(
                  label: strings.topCategory,
                  value: topCategory,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InsightCard(
                  label: strings.avgDailySpend,
                  value: AppFormatters.formatCurrency(
                    avgDaily,
                    symbol: settings.currencySymbol,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _InsightCard(
                  label: mode == FinanceMode.business
                      ? strings.profitMargin
                      : strings.savingsRate,
                  value: '${rate.toStringAsFixed(1)}%',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InsightCard(
                  label: strings.entryCount,
                  value: '$txCount',
                ),
              ),
            ],
          ),

          if (mode == FinanceMode.study) ...[
            const SizedBox(height: 14),
            Builder(
              builder: (_) {
                final split = controller.studyExpenseSplit();
                return StudySplitCard(
                  academicAmount: split.academic,
                  pocketAmount: split.pocket,
                  currencySymbol: settings.currencySymbol,
                  strings: strings,
                );
              },
            ),
          ],

          const SizedBox(height: 14),
          MinimalCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.cashflowTitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                CashflowBarChart(
                  buckets: controller.last7DaysCashflow(),
                  incomeLabel: strings.income,
                  expenseLabel: strings.expense,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          MinimalCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.categoryBreakdown,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                CategoryDonutChart(
                  items: breakdown,
                  currencySymbol: settings.currencySymbol,
                  isBengali: isBn,
                  emptyText: strings.noExpenseChart,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return MinimalCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 16,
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
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
