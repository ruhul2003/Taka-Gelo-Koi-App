import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/app_settings.dart';
import '../models/category_item.dart';
import '../models/transaction_item.dart';
import '../state/finance_controller.dart';
import '../widgets/notification_bell_button.dart';
import '../widgets/ocean_glass_backdrop.dart';
import '../widgets/taka_logo.dart';
import 'entry_sheet.dart';

enum _LedgerTab { all, income, expense, categories }

class LedgerScreen extends StatefulWidget {
  const LedgerScreen({
    super.key,
    required this.controller,
    required this.onOpenDrawer,
    this.onBack,
  });

  final FinanceController controller;
  final VoidCallback onOpenDrawer;
  final VoidCallback? onBack;

  @override
  State<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends State<LedgerScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  _LedgerTab _activeTab = _LedgerTab.all;
  String? _selectedCategoryId;
  bool _showSearch = false;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final settings = controller.settings;
    final isBn = settings.isBengali;
    final strings = AppStrings(isBn);
    final mode = controller.activeMode;

    final allModeTx = controller.transactionsForMode();
    final totalIncome = controller.totalIncome();
    final totalExpense = controller.totalExpense();
    final totalBalance = controller.currentBalance();
    final savingsRate = controller.savingsRatePercent();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    final filtered = allModeTx.where((item) {
      if (_activeTab == _LedgerTab.income &&
          item.type != TransactionType.income) {
        return false;
      }
      if (_activeTab == _LedgerTab.expense &&
          item.type != TransactionType.expense) {
        return false;
      }
      if (_activeTab == _LedgerTab.categories &&
          _selectedCategoryId != null &&
          item.categoryId != _selectedCategoryId) {
        return false;
      }
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        final matchesTitle = item.title.toLowerCase().contains(q);
        final matchesNote = item.note.toLowerCase().contains(q);
        final matchesParty = item.counterparty.toLowerCase().contains(q);
        if (!matchesTitle && !matchesNote && !matchesParty) return false;
      }
      return true;
    }).toList();

    final expenseCategories =
        AppCategories.forModeAndType(mode, TransactionType.expense);

    return OceanGlassBackdrop(
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Logo + Greeting + Search + Bell + Menu Row
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
              child: Row(
                children: [
                  if (widget.onBack != null) ...[
                    GlassIconButtonBox(
                      child: IconButton(
                        onPressed: widget.onBack,
                        padding: const EdgeInsets.all(6),
                        constraints: const BoxConstraints(
                          minWidth: 38,
                          minHeight: 38,
                        ),
                        tooltip: isBn ? 'ফিরে যান' : 'Back',
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: scheme.onSurface,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  const TakaWalletLogo(size: 38),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isBn
                              ? 'স্বাগতম, ${settings.userName}'
                              : 'Hello, ${settings.userName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: scheme.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${isBn ? 'পূর্ণ লেজার' : 'Full Ledger'} · ${strings.modeLabel(mode)}',
                          style: TextStyle(
                            color: scheme.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GlassIconButtonBox(
                    child: IconButton(
                      onPressed: () {
                        setState(() {
                          _showSearch = !_showSearch;
                          if (!_showSearch) {
                            _searchCtrl.clear();
                            _query = '';
                          }
                        });
                      },
                      padding: const EdgeInsets.all(6),
                      constraints: const BoxConstraints(
                        minWidth: 38,
                        minHeight: 38,
                      ),
                      icon: Icon(
                        _showSearch ? Icons.close_rounded : Icons.search_rounded,
                        color: scheme.onSurface,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GlassIconButtonBox(
                    child: IconButton(
                      onPressed: () => controller.setThemeChoice(
                        isDark ? AppThemeChoice.light : AppThemeChoice.dark,
                      ),
                      padding: const EdgeInsets.all(6),
                      constraints: const BoxConstraints(
                        minWidth: 38,
                        minHeight: 38,
                      ),
                      icon: Icon(
                        isDark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        color: scheme.onSurface,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GlassIconButtonBox(
                    child: NotificationBellButton(
                      count: controller.triggeredAlerts(mode).length,
                      iconColor: scheme.onSurface,
                      tooltip: strings.alertsTitle,
                      onPressed: () => showAlertsSheet(
                        context,
                        controller: controller,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GlassIconButtonBox(
                    child: IconButton(
                      onPressed: widget.onOpenDrawer,
                      padding: const EdgeInsets.all(6),
                      constraints: const BoxConstraints(
                        minWidth: 38,
                        minHeight: 38,
                      ),
                      icon: Icon(
                        Icons.menu_rounded,
                        color: scheme.onSurface,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (_showSearch)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: TextField(
                  controller: _searchCtrl,
                  autofocus: true,
                  style: TextStyle(color: scheme.onSurface, fontSize: 13.5),
                  onChanged: (value) => setState(() => _query = value.trim()),
                  decoration: InputDecoration(
                    hintText: strings.searchHint,
                    hintStyle: TextStyle(color: scheme.onSurface.withAlpha(135)),
                    fillColor: isDark
                        ? Colors.white.withAlpha(18)
                        : Colors.white.withAlpha(190),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: scheme.onSurface.withAlpha(170),
                      size: 19,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: isDark
                            ? Colors.white.withAlpha(32)
                            : Colors.white.withAlpha(235),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: scheme.primary),
                    ),
                  ),
                ),
              ),

            // Total Balance Frosted Ocean-Teal Glass Card
            FrostedGlassPanel(
              useDarkHeroTint: true,
              borderRadius: 24,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    Text(
                      isBn ? 'মোট ব্যালেন্স' : 'Total Balance',
                      style: TextStyle(
                        color: Colors.white.withAlpha(170),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppFormatters.formatCurrency(
                        totalBalance,
                        symbol: settings.currencySymbol,
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Inner Income / Expenses summary pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(55),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Text(
                            '${strings.income} ',
                            style: TextStyle(
                              color: Colors.white.withAlpha(155),
                              fontSize: 12.5,
                            ),
                          ),
                          Text(
                            AppFormatters.formatCurrency(
                              totalIncome,
                              symbol: settings.currencySymbol,
                            ),
                            style: TextStyle(
                              color: AppColors.incomeOnDark,
                              fontSize: totalIncome > totalExpense
                                  ? 15
                                  : (totalExpense > totalIncome ? 13 : 13.5),
                              fontWeight: totalIncome > totalExpense
                                  ? FontWeight.w900
                                  : (totalExpense > totalIncome
                                      ? FontWeight.w500
                                      : FontWeight.w700),
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.incomeOnDark.withAlpha(38),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${savingsRate >= 0 ? '+' : ''}${savingsRate.toStringAsFixed(0)}%',
                              style: const TextStyle(
                                color: AppColors.incomeOnDark,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${isBn ? 'ব্যয়' : 'Expenses'} ',
                            style: TextStyle(
                              color: Colors.white.withAlpha(155),
                              fontSize: 12.5,
                            ),
                          ),
                          Text(
                            AppFormatters.formatCurrency(
                              totalExpense,
                              symbol: settings.currencySymbol,
                            ),
                            style: TextStyle(
                              color: AppColors.blushPink,
                              fontSize: totalExpense > totalIncome
                                  ? 15
                                  : (totalIncome > totalExpense ? 13 : 13.5),
                              fontWeight: totalExpense > totalIncome
                                  ? FontWeight.w900
                                  : (totalIncome > totalExpense
                                      ? FontWeight.w500
                                      : FontWeight.w700),
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Filter Tabs: All | Income | Expenses | Categories
                    Row(
                      children: [
                        _CardFilterTab(
                          label: strings.all,
                          selected: _activeTab == _LedgerTab.all,
                          onTap: () => setState(() {
                            _activeTab = _LedgerTab.all;
                            _selectedCategoryId = null;
                          }),
                        ),
                        const SizedBox(width: 8),
                        _CardFilterTab(
                          label: strings.income,
                          selected: _activeTab == _LedgerTab.income,
                          onTap: () => setState(() {
                            _activeTab = _LedgerTab.income;
                            _selectedCategoryId = null;
                          }),
                        ),
                        const SizedBox(width: 8),
                        _CardFilterTab(
                          label: isBn ? 'ব্যয়' : 'Expenses',
                          selected: _activeTab == _LedgerTab.expense,
                          onTap: () => setState(() {
                            _activeTab = _LedgerTab.expense;
                            _selectedCategoryId = null;
                          }),
                        ),
                        const SizedBox(width: 8),
                        _CardFilterTab(
                          label: isBn ? 'খাত' : 'Categories',
                          selected: _activeTab == _LedgerTab.categories,
                          onTap: () => setState(() {
                            _activeTab = _LedgerTab.categories;
                          }),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            if (_activeTab == _LedgerTab.categories) ...[
              const SizedBox(height: 6),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: expenseCategories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final cat = expenseCategories[i];
                    final selected = _selectedCategoryId == cat.id;
                    return ChoiceChip(
                      label: Text(cat.localizedName(isBn)),
                      selected: selected,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _selectedCategoryId = selected ? null : cat.id;
                        });
                      },
                    );
                  },
                ),
              ),
            ],

            // Transactions Section Header
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
              child: Row(
                children: [
                  Text(
                    isBn ? 'লেনদেন তালিকা' : 'Transactions',
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${filtered.length} ${isBn ? 'টি' : 'items'}',
                      style: TextStyle(
                        color: scheme.onSurface.withAlpha(185),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Transactions List
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: KeyedSubtree(
                  key: ValueKey(
                    '${_activeTab.name}_${_selectedCategoryId ?? 'all'}',
                  ),
                  child: filtered.isEmpty
                      ? Center(
                      child: Text(
                        strings.noTransactionsTitle,
                        style: TextStyle(
                          color: scheme.onSurface.withAlpha(155),
                          fontSize: 14,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 12,
                        thickness: 1.2,
                        color: isDark
                            ? Colors.white.withAlpha(42)
                            : AppColors.midnightTop.withAlpha(46),
                      ),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        final cat = AppCategories.byId(
                          item.categoryId,
                          item.mode,
                          item.type,
                        );
                        final isExpense = item.type == TransactionType.expense;
                        final amountColor = isExpense
                            ? (isDark
                                ? AppColors.expenseOnDark
                                : AppColors.expense)
                            : (isDark
                                ? AppColors.incomeOnDark
                                : AppColors.income);

                        return Dismissible(
                          key: ValueKey('ledger_${item.id}'),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              color: AppColors.expense.withAlpha(45),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.expense,
                            ),
                          ),
                          onDismissed: (_) {
                            controller.deleteTransaction(item.id);
                            ScaffoldMessenger.of(context)
                              ..clearSnackBars()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(strings.entryDeleted),
                                  action: SnackBarAction(
                                    label: strings.undo,
                                    textColor: scheme.primary,
                                    onPressed: () =>
                                        controller.addTransaction(item),
                                  ),
                                ),
                              );
                          },
                          child: InkWell(
                            onTap: () => showTransactionEntrySheet(
                              context,
                              controller: controller,
                              existing: item,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppColors.darkSurfaceElevated
                                          : AppColors.lightSurface,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: isDark
                                            ? AppColors.darkBorder
                                            : AppColors.paleMist,
                                      ),
                                    ),
                                    child: Icon(
                                      cat.icon,
                                      color: scheme.primary,
                                      size: 19,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: scheme.onSurface,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${AppFormatters.formatDate(item.date, settings.language)} · ${cat.localizedName(isBn)} · ${item.paymentMethod.label(isBn)}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: scheme.onSurface
                                                .withAlpha(145),
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    AppFormatters.formatCurrency(
                                      item.amount,
                                      symbol: settings.currencySymbol,
                                      showSign: true,
                                      isExpense: isExpense,
                                    ),
                                    style: TextStyle(
                                      color: amountColor,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardFilterTab extends StatelessWidget {
  const _CardFilterTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.sageAqua : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.lightText : Colors.white.withAlpha(165),
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
