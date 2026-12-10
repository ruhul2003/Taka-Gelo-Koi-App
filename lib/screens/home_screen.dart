import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/app_settings.dart';
import '../models/category_item.dart';
import '../models/finance_mode.dart';
import '../models/transaction_item.dart';
import '../state/finance_controller.dart';
import '../widgets/minimal_card.dart';
import '../widgets/study_split_card.dart';
import '../widgets/taka_logo.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/wave_curve_clipper.dart';
import 'entry_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onSeeAllLedger,
    required this.onOpenBudgetEditor,
    required this.onOpenDrawer,
  });

  final FinanceController controller;
  final VoidCallback onSeeAllLedger;
  final Future<void> Function(FinanceMode mode) onOpenBudgetEditor;
  final VoidCallback onOpenDrawer;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime? _selectedDay;

  static const _weekdaysEn = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
  static const _weekdaysBn = ['সোম', 'মঙ্গল', 'বুধ', 'বৃহঃ', 'শুক্র', 'শনি', 'রবি'];

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final settings = controller.settings;
    final isBn = settings.isBengali;
    final strings = AppStrings(isBn);
    final mode = controller.activeMode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetColor = isDark ? AppColors.darkBg : AppColors.lavenderSheet;

    final currentBalance = controller.currentBalance();
    final income = controller.totalIncome();
    final expense = controller.totalExpense();
    final monthlySpent = controller.currentMonthExpense(mode);
    final budgetLimit = controller.activeMonthlyBudget(mode);
    final budgetRatio =
        budgetLimit > 0 ? (monthlySpent / budgetLimit).clamp(0.0, 1.0) : 0.0;

    final allModeTx = controller.transactionsForMode();
    final filteredTx = _selectedDay == null
        ? allModeTx
        : allModeTx.where((tx) {
            return tx.date.year == _selectedDay!.year &&
                tx.date.month == _selectedDay!.month &&
                tx.date.day == _selectedDay!.day;
          }).toList();

    final expenseCategories =
        AppCategories.forModeAndType(mode, TransactionType.expense);
    final totalsByCategory = <String, double>{};
    for (final tx
        in filteredTx.where((t) => t.type == TransactionType.expense)) {
      totalsByCategory.update(
        tx.categoryId,
        (v) => v + tx.amount,
        ifAbsent: () => tx.amount,
      );
    }

    final now = DateTime.now();
    final recentDays = List.generate(5, (i) {
      return DateTime(now.year, now.month, now.day - (4 - i));
    });

    return Container(
      color: sheetColor,
      child: CustomScrollView(
        slivers: [
          // ---------------- TALLER UPPER MIDNIGHT INDIGO PANEL ----------------
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0E1329),
                    Color(0xFF1A2247),
                  ],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: Logo on Top-Left + Brand Title + Language / Theme / Sidebar button on Right
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 14, 12, 16),
                      child: Row(
                        children: [
                          const TakaWalletLogo(size: 42),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Taka Gelo Koi',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 19.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                Text(
                                  'টাকা গেল কই',
                                  style: TextStyle(
                                    color: Colors.white.withAlpha(155),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => controller.setLanguage(
                              isBn ? AppLanguage.en : AppLanguage.bn,
                            ),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(42, 36),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              backgroundColor: Colors.white.withAlpha(16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                            child: Text(
                              isBn ? 'EN' : 'বাং',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => controller.setThemeChoice(
                              isDark
                                  ? AppThemeChoice.light
                                  : AppThemeChoice.dark,
                            ),
                            icon: Icon(
                              isDark
                                  ? Icons.light_mode_outlined
                                  : Icons.dark_mode_outlined,
                              color: Colors.white.withAlpha(225),
                              size: 22,
                            ),
                          ),
                          IconButton(
                            onPressed: widget.onOpenDrawer,
                            tooltip: isBn ? 'মেনু' : 'Menu',
                            icon: const Icon(
                              Icons.menu_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Daily | Business | Study Costs Tabs on Dashboard
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(16),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withAlpha(20),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: FinanceMode.values.map((m) {
                            final selected = m == mode;
                            return GestureDetector(
                              onTap: () {
                                if (!selected) {
                                  HapticFeedback.selectionClick();
                                  setState(() => _selectedDay = null);
                                  controller.setActiveMode(m);
                                }
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  gradient: selected
                                      ? const LinearGradient(
                                          colors: [
                                            Color(0xFF6B7BFF),
                                            Color(0xFF4F5CEB),
                                          ],
                                        )
                                      : null,
                                  borderRadius: BorderRadius.circular(999),
                                  boxShadow: selected
                                      ? [
                                          BoxShadow(
                                            color: AppColors.indigoGlow
                                                .withAlpha(110),
                                            blurRadius: 12,
                                            offset: const Offset(0, 3),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Text(
                                  strings.modeLabel(m),
                                  style: TextStyle(
                                    color: selected
                                        ? Colors.white
                                        : Colors.white.withAlpha(175),
                                    fontSize: 13.5,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Current Balance + Glass Stat Cards + Monthly Budget (taller upper half)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isBn
                                ? 'বর্তমান ব্যালেন্স · Current Balance'
                                : 'Current Balance · চলতি ব্যালেন্স',
                            style: TextStyle(
                              color: Colors.white.withAlpha(175),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppFormatters.formatCurrency(
                              currentBalance,
                              symbol: settings.currencySymbol,
                            ),
                            style: TextStyle(
                              color: currentBalance < 0
                                  ? const Color(0xFFFCA5A5)
                                  : Colors.white,
                              fontSize: 38,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),

                          // 2 Glass Stat Cards (Income / আয় & Expense / ব্যয়)
                          Row(
                            children: [
                              Expanded(
                                child: _GlassStatBox(
                                  icon: Icons.arrow_upward_rounded,
                                  iconColor: AppColors.income,
                                  amount: AppFormatters.formatCurrency(
                                    income,
                                    symbol: settings.currencySymbol,
                                  ),
                                  subtitle: isBn ? 'আয় / Income' : 'Income / আয়',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _GlassStatBox(
                                  icon: Icons.arrow_downward_rounded,
                                  iconColor: AppColors.expense,
                                  amount: AppFormatters.formatCurrency(
                                    expense,
                                    symbol: settings.currencySymbol,
                                  ),
                                  subtitle:
                                      isBn ? 'ব্যয় / Expense' : 'Expense / ব্যয়',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),

                          // Monthly Budget Bar (tap to edit)
                          GestureDetector(
                            onTap: () => widget.onOpenBudgetEditor(mode),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${isBn ? 'মাসিক বাজেট' : 'Monthly Budget'} · ${AppFormatters.formatCurrency(monthlySpent, symbol: settings.currencySymbol)} / ${AppFormatters.formatCurrency(budgetLimit, symbol: settings.currencySymbol)}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white.withAlpha(195),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${(budgetRatio * 100).round()}% ${isBn ? 'ব্যবহৃত' : 'used'}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withAlpha(24),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: FractionallySizedBox(
                                    alignment: Alignment.centerLeft,
                                    widthFactor: budgetRatio.clamp(0.04, 1.0),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: budgetRatio >= 0.9
                                              ? [
                                                  AppColors.expense,
                                                  AppColors.warning,
                                                ]
                                              : [
                                                  const Color(0xFF5D6CFF),
                                                  const Color(0xFF7DE2FC),
                                                ],
                                        ),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF7DE2FC)
                                                .withAlpha(130),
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
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Curvier S-Wave Divider into Lavender-Ice sheet
                    WaveTransition(bottomColor: sheetColor, height: 64),
                  ],
                ),
              ),
            ),
          ),

          // ---------------- LOWER LAVENDER-ICE SHEET ----------------
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // 1. Latest Transactions right on TOP of the lower sheet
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
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: widget.onSeeAllLedger,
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
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (filteredTx.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: Text(
                              strings.noTransactionsTitle,
                              style: TextStyle(
                                fontSize: 14,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withAlpha(150),
                              ),
                            ),
                          ),
                        )
                      else
                        ...filteredTx.take(5).map((item) {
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

                if (mode == FinanceMode.business) ...[
                  const SizedBox(height: 12),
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
                  const SizedBox(height: 12),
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

                const SizedBox(height: 16),

                // 2. Date Vertical Strip + Recent Categories 2-Column Section
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 68,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 6, bottom: 10),
                            child: Text(
                              isBn ? 'তারিখ' : 'Date',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withAlpha(160),
                              ),
                            ),
                          ),
                          ...recentDays.map((day) {
                            final isSelected = _selectedDay != null &&
                                _selectedDay!.year == day.year &&
                                _selectedDay!.month == day.month &&
                                _selectedDay!.day == day.day;
                            final weekday = isBn
                                ? _weekdaysBn[day.weekday - 1]
                                : _weekdaysEn[day.weekday - 1];
                            final dayStr = day.day.toString().padLeft(2, '0');
                            final hasActivity = allModeTx.any(
                              (t) =>
                                  t.date.year == day.year &&
                                  t.date.month == day.month &&
                                  t.date.day == day.day,
                            );

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: GestureDetector(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    _selectedDay = isSelected ? null : day;
                                  });
                                },
                                child: Row(
                                  children: [
                                    Container(
                                      width: 4,
                                      height: 4,
                                      margin: const EdgeInsets.only(right: 4),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isSelected
                                            ? AppColors.indigoGlow
                                            : (hasActivity
                                                ? AppColors.indigoGlow
                                                    .withAlpha(110)
                                                : Colors.transparent),
                                      ),
                                    ),
                                    Expanded(
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 180),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 9,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? AppColors.indigoGlow
                                              : (isDark
                                                  ? AppColors.darkSurface
                                                  : AppColors.lavenderTile),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: isSelected
                                                ? AppColors.indigoGlow
                                                : (isDark
                                                    ? AppColors.darkBorder
                                                    : Colors.white),
                                          ),
                                          boxShadow: isDark
                                              ? null
                                              : [
                                                  BoxShadow(
                                                    color: AppColors
                                                        .lavenderShadowDark
                                                        .withAlpha(155),
                                                    blurRadius: 8,
                                                    offset: const Offset(2, 4),
                                                  ),
                                                ],
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              weekday,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: isSelected
                                                    ? Colors.white
                                                        .withAlpha(225)
                                                    : Theme.of(context)
                                                        .colorScheme
                                                        .onSurface
                                                        .withAlpha(145),
                                              ),
                                            ),
                                            const SizedBox(height: 1),
                                            Text(
                                              dayStr,
                                              style: TextStyle(
                                                fontSize: 17,
                                                fontWeight: FontWeight.w800,
                                                color: isSelected
                                                    ? Colors.white
                                                    : Theme.of(context)
                                                        .colorScheme
                                                        .onSurface,
                                                fontFeatures: const [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 4, bottom: 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    isBn
                                        ? 'সাম্প্রতিক খাত'
                                        : 'Recent Categories',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withAlpha(160),
                                    ),
                                  ),
                                ),
                                if (_selectedDay != null)
                                  GestureDetector(
                                    onTap: () =>
                                        setState(() => _selectedDay = null),
                                    child: Text(
                                      strings.all,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.indigoGlow,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          ...expenseCategories.take(5).map((cat) {
                            final spent = totalsByCategory[cat.id] ?? 0;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: MinimalCard(
                                borderRadius: 16,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                                onTap: () => showTransactionEntrySheet(
                                  context,
                                  controller: controller,
                                  initialCategoryId: cat.id,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .surfaceContainerHighest,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        cat.icon,
                                        size: 19,
                                        color: cat.color,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        cat.localizedName(isBn),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      AppFormatters.formatCurrency(
                                        spent,
                                        symbol: settings.currencySymbol,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _deleteWithUndo(
    BuildContext context,
    AppStrings strings,
    TransactionItem item,
  ) {
    widget.controller.deleteTransaction(item.id);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(strings.entryDeleted),
          action: SnackBarAction(
            label: strings.undo,
            textColor: AppColors.indigoLight,
            onPressed: () => widget.controller.addTransaction(item),
          ),
        ),
      );
  }
}

class _GlassStatBox extends StatelessWidget {
  const _GlassStatBox({
    required this.icon,
    required this.iconColor,
    required this.amount,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final String amount;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withAlpha(24)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconColor.withAlpha(42),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  amount,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withAlpha(160),
                    fontSize: 12.5,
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
