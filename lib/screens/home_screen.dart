import 'package:flutter/material.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../models/app_settings.dart';
import '../models/finance_mode.dart';
import '../models/transaction_item.dart';
import '../state/finance_controller.dart';
import '../widgets/balance_hero_card.dart';
import '../widgets/budget_progress_card.dart';
import '../widgets/category_donut_chart.dart';
import '../widgets/minimal_card.dart';
import '../widgets/mode_switcher.dart';
import '../widgets/study_split_card.dart';
import '../widgets/transaction_tile.dart';
import 'entry_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onSeeAllLedger,
    required this.onOpenBudgetEditor,
  });

  final FinanceController controller;
  final VoidCallback onSeeAllLedger;
  final Future<void> Function(FinanceMode mode) onOpenBudgetEditor;

  @override
  Widget build(BuildContext context) {
    final settings = controller.settings;
    final isBn = settings.isBengali;
    final strings = AppStrings(isBn);
    final scheme = Theme.of(context).colorScheme;
    final mode = controller.activeMode;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final income = controller.totalIncome();
    final expense = controller.totalExpense();
    final balance = controller.balance();
    final transactions = controller.transactionsForMode();

    String? badgeText;
    var badgePositive = true;
    if (mode == FinanceMode.business) {
      final margin = controller.profitMarginPercent();
      badgeText = '${strings.profitMargin}: ${margin.toStringAsFixed(0)}%';
      badgePositive = margin >= 0;
    } else {
      final rate = controller.savingsRatePercent();
      badgeText = '${strings.savingsRate}: ${rate.toStringAsFixed(0)}%';
      badgePositive = rate >= 0;
    }

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          titleSpacing: 16,
          title: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: scheme.primary.withAlpha(28),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: scheme.primary.withAlpha(80)),
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 18,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Text.rich(
                TextSpan(
                  children: isBn
                      ? [
                          const TextSpan(text: 'টাকা গেল '),
                          TextSpan(
                            text: 'কই ?',
                            style: TextStyle(color: scheme.primary),
                          ),
                        ]
                      : [
                          const TextSpan(text: 'Taka Gelo '),
                          TextSpan(
                            text: 'Koi?',
                            style: TextStyle(color: scheme.primary),
                          ),
                        ],
                ),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                controller.setLanguage(
                  isBn ? AppLanguage.en : AppLanguage.bn,
                );
              },
              style: TextButton.styleFrom(
                minimumSize: const Size(42, 34),
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              child: Text(
                isBn ? 'EN' : 'বাং',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: scheme.primary,
                ),
              ),
            ),
            IconButton(
              tooltip: strings.themeMode,
              onPressed: () {
                controller.setThemeChoice(
                  isDark ? AppThemeChoice.light : AppThemeChoice.dark,
                );
              },
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                size: 20,
              ),
            ),
            const SizedBox(width: 4),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 100),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              ModeSwitcher(
                activeMode: mode,
                strings: strings,
                onSelected: controller.setActiveMode,
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  strings.modeDescription(mode),
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurface.withAlpha(155),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Time period filter pills
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: TimePeriodFilter.values.map((period) {
                    final selected = controller.periodFilter == period;
                    final label = switch (period) {
                      TimePeriodFilter.today => strings.periodToday,
                      TimePeriodFilter.week => strings.periodWeek,
                      TimePeriodFilter.month => strings.periodMonth,
                      TimePeriodFilter.all => strings.periodAll,
                    };
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(label),
                        selected: selected,
                        visualDensity: VisualDensity.compact,
                        onSelected: (_) => controller.setPeriodFilter(period),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),

              BalanceHeroCard(
                mode: mode,
                balance: balance,
                income: income,
                expense: expense,
                currencySymbol: settings.currencySymbol,
                strings: strings,
                secondaryBadgeText: badgeText,
                secondaryBadgePositive: badgePositive,
              ),

              if (mode == FinanceMode.business) ...[
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: BusinessFilter.values.map((filter) {
                      final selected = controller.businessFilter == filter;
                      final label = switch (filter) {
                        BusinessFilter.all => strings.businessFilterAll,
                        BusinessFilter.sales => strings.businessFilterSales,
                        BusinessFilter.customerPayments =>
                          strings.businessFilterCustomer,
                        BusinessFilter.operating =>
                          strings.businessFilterOperating,
                      };
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(label),
                          selected: selected,
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) =>
                              controller.setBusinessFilter(filter),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],

              if (mode == FinanceMode.study) ...[
                const SizedBox(height: 14),
                Builder(
                  builder: (context) {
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
              BudgetProgressCard(
                spent: controller.currentMonthExpense(mode),
                limit: controller.activeMonthlyBudget(mode),
                currencySymbol: settings.currencySymbol,
                strings: strings,
                onEditBudget: () => onOpenBudgetEditor(mode),
              ),

              const SizedBox(height: 14),
              MinimalCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          strings.recentTransactions,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: onSeeAllLedger,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            strings.seeAll,
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (transactions.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 32,
                                color: scheme.onSurface.withAlpha(110),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                strings.noTransactionsTitle,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                strings.noTransactionsSubtitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: scheme.onSurface.withAlpha(145),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...transactions.take(5).map((item) {
                        return TransactionTile(
                          item: item,
                          language: settings.language,
                          currencySymbol: settings.currencySymbol,
                          onTap: () => showTransactionEntrySheet(
                            context,
                            controller: controller,
                            existing: item,
                          ),
                          onDismissed: () =>
                              _deleteWithUndo(context, strings, item),
                        );
                      }),
                  ],
                ),
              ),

              if (mode == FinanceMode.daily) ...[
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
                        items: controller.expenseCategoryBreakdown(),
                        currencySymbol: settings.currencySymbol,
                        isBengali: isBn,
                        emptyText: strings.noExpenseChart,
                      ),
                    ],
                  ),
                ),
              ],
            ]),
          ),
        ),
      ],
    );
  }

  void _deleteWithUndo(
    BuildContext context,
    AppStrings strings,
    TransactionItem item,
  ) {
    controller.deleteTransaction(item.id);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(strings.entryDeleted),
          action: SnackBarAction(
            label: strings.undo,
            textColor: AppColors.indigoLight,
            onPressed: () => controller.addTransaction(item),
          ),
        ),
      );
  }
}
