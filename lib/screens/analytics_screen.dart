import 'package:flutter/material.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/app_settings.dart';
import '../models/finance_mode.dart';
import '../state/finance_controller.dart';
import '../widgets/cashflow_bar_chart.dart';
import '../widgets/category_donut_chart.dart';
import '../widgets/date_capsule_strip.dart';
import '../widgets/midnight_top_header.dart';
import '../widgets/minimal_card.dart';
import '../widgets/neumorphic_tile.dart';
import '../widgets/notification_bell_button.dart';
import '../widgets/ocean_glass_backdrop.dart';
import '../widgets/study_split_card.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({
    super.key,
    required this.controller,
    required this.onOpenDrawer,
    this.onBack,
  });

  final FinanceController controller;
  final VoidCallback onOpenDrawer;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final settings = controller.settings;
    final isBn = settings.isBengali;
    final strings = AppStrings(isBn);
    final mode = controller.activeMode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    final breakdown = controller.expenseCategoryBreakdown();
    final topCategory = breakdown.isNotEmpty
        ? breakdown.first.category.localizedName(isBn)
        : '—';
    final avgDaily = controller.averageDailyExpense();
    final txCount = controller.transactionsForMode().length;
    final income = controller.totalIncome();
    final expense = controller.totalExpense();
    final rate = mode == FinanceMode.business
        ? controller.profitMarginPercent()
        : controller.savingsRatePercent();
    final buckets = controller.last7DaysCashflow();

    return OceanGlassBackdrop(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MidnightTopHeader(
                  userName: settings.userName,
                  isBengali: isBn,
                  onDarkBackground: isDark,
                  alertCount: controller.triggeredAlerts(mode).length,
                  onToggleTheme: () => controller.setThemeChoice(
                    isDark ? AppThemeChoice.light : AppThemeChoice.dark,
                  ),
                  onOpenAlerts: () => showAlertsSheet(
                    context,
                    controller: controller,
                  ),
                  onBack: onBack,
                  onOpenDrawer: onOpenDrawer,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 17,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withAlpha(145),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            strings.navAnalytics,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // 3x2 Neumorphic Insight Grid
                      GridView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 10,
                          mainAxisExtent: 132,
                        ),
                        children: [
                          NeumorphicTile(
                            icon: Icons.arrow_downward_rounded,
                            iconColor: isDark
                                ? AppColors.incomeOnDark
                                : AppColors.income,
                            title: strings.income,
                            subtitle: AppFormatters.formatCurrency(
                              income,
                              symbol: settings.currencySymbol,
                            ),
                            emphasize: income > expense,
                            subdued: expense > income,
                          ),
                          NeumorphicTile(
                            icon: Icons.arrow_upward_rounded,
                            iconColor: isDark
                                ? AppColors.expenseOnDark
                                : AppColors.expense,
                            title: strings.expense,
                            subtitle: AppFormatters.formatCurrency(
                              expense,
                              symbol: settings.currencySymbol,
                            ),
                            emphasize: expense > income,
                            subdued: income > expense,
                          ),
                          NeumorphicTile(
                            icon: Icons.pie_chart_outline_rounded,
                            iconColor: scheme.primary,
                            title: mode == FinanceMode.business
                                ? strings.profitMargin
                                : strings.savingsRate,
                            subtitle: '${rate.toStringAsFixed(1)}%',
                          ),
                          NeumorphicTile(
                            icon: Icons.local_fire_department_outlined,
                            iconColor: scheme.primary,
                            title: strings.topCategory,
                            subtitle: topCategory,
                            allowMultilineValue: true,
                          ),
                          NeumorphicTile(
                            icon: Icons.bolt_outlined,
                            iconColor: scheme.primary,
                            title: strings.avgDailySpend,
                            subtitle: AppFormatters.formatCurrency(
                              avgDaily,
                              symbol: settings.currencySymbol,
                            ),
                          ),
                          NeumorphicTile(
                            icon: Icons.receipt_long_outlined,
                            iconColor: scheme.primary,
                            title: strings.entryCount,
                            subtitle: '$txCount',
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
                      const SizedBox(height: 14),
                      FrostedGlassPanel(
                        useDarkHeroTint: true,
                        borderRadius: 24,
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.cashflowTitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 14),
                            DateCapsuleStrip(
                              buckets: buckets,
                              currencySymbol: settings.currencySymbol,
                              isBengali: isBn,
                            ),
                            const SizedBox(height: 16),
                            Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme:
                                    Theme.of(context).colorScheme.copyWith(
                                          onSurface: Colors.white,
                                          outline: Colors.white.withAlpha(26),
                                        ),
                              ),
                              child: CashflowBarChart(
                                buckets: buckets,
                                incomeLabel: strings.income,
                                expenseLabel: strings.expense,
                                incomeColor: AppColors.incomeOnDark,
                                expenseColor: AppColors.expenseOnDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 115),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
