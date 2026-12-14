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
import '../widgets/taka_logo.dart';
import 'entry_sheet.dart';

enum _LedgerTab { all, income, expense, categories }

class LedgerScreen extends StatefulWidget {
  const LedgerScreen({
    super.key,
    required this.controller,
    required this.onOpenDrawer,
  });

  final FinanceController controller;
  final VoidCallback onOpenDrawer;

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final fgColor = isDark ? Colors.white : scheme.onSurface;
    final mutedFg = isDark ? Colors.white.withAlpha(150) : scheme.onSurface.withAlpha(155);
    final cardBg = isDark ? const Color(0xFF1A2142) : AppColors.lavenderTile;
    final cardBorder = isDark ? Colors.white.withAlpha(26) : Colors.white.withAlpha(235);

    final allModeTx = controller.transactionsForMode();
    final totalIncome = controller.totalIncome();
    final totalExpense = controller.totalExpense();
    final totalBalance = controller.currentBalance();
    final savingsRate = controller.savingsRatePercent();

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

    return Container(
      decoration: BoxDecoration(
        color: isDark ? null : AppColors.lavenderSheet,
        gradient: isDark
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF0D1126),
                  Color(0xFF151B3A),
                ],
              )
            : null,
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Logo + Greeting + Search + Theme Toggle + Menu Row
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 10, 10),
              child: Row(
                children: [
                  const TakaWalletLogo(size: 40),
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
                            color: fgColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Taka Gelo Koi · ${strings.modeLabel(mode)}',
                          style: TextStyle(
                            color: mutedFg,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _showSearch = !_showSearch;
                        if (!_showSearch) {
                          _searchCtrl.clear();
                          _query = '';
                        }
                      });
                    },
                    icon: Icon(
                      _showSearch ? Icons.close_rounded : Icons.search_rounded,
                      color: fgColor,
                      size: 22,
                    ),
                  ),
                  IconButton(
                    onPressed: () => controller.setThemeChoice(
                      isDark ? AppThemeChoice.light : AppThemeChoice.dark,
                    ),
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      color: fgColor,
                      size: 22,
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onOpenDrawer,
                    icon: Icon(
                      Icons.menu_rounded,
                      color: fgColor,
                      size: 24,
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
                  style: TextStyle(color: fgColor, fontSize: 13.5),
                  onChanged: (value) => setState(() => _query = value.trim()),
                  decoration: InputDecoration(
                    hintText: strings.searchHint,
                    hintStyle: TextStyle(color: mutedFg),
                    fillColor: isDark
                        ? Colors.white.withAlpha(18)
                        : AppColors.lavenderTile,
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: mutedFg,
                      size: 19,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: isDark
                            ? Colors.white.withAlpha(28)
                            : AppColors.lightBorder,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          const BorderSide(color: AppColors.indigoGlow),
                    ),
                  ),
                ),
              ),

            // Total Balance Card with extra shadows
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: cardBorder),
                  boxShadow: isDark
                      ? [
                          BoxShadow(
                            color: Colors.black.withAlpha(115),
                            blurRadius: 22,
                            offset: const Offset(0, 10),
                          ),
                          BoxShadow(
                            color: AppColors.indigoGlow.withAlpha(28),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [
                          const BoxShadow(
                            color: AppColors.lavenderShadowLight,
                            blurRadius: 14,
                            offset: Offset(-5, -5),
                          ),
                          BoxShadow(
                            color: AppColors.lavenderShadowDark.withAlpha(205),
                            blurRadius: 22,
                            spreadRadius: 1,
                            offset: const Offset(6, 10),
                          ),
                        ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isBn ? 'মোট ব্যালেন্স' : 'Total Balance',
                      style: TextStyle(
                        color: mutedFg,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppFormatters.formatCurrency(
                        totalBalance,
                        symbol: settings.currencySymbol,
                      ),
                      style: TextStyle(
                        color: fgColor,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                        fontFeatures: const [FontFeature.tabularFigures()],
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
                        color: isDark
                            ? Colors.black.withAlpha(65)
                            : AppColors.lightSurfaceElevated,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(isDark ? 65 : 14),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Text(
                            '${strings.income} ',
                            style: TextStyle(
                              color: mutedFg,
                              fontSize: 12.5,
                            ),
                          ),
                          Text(
                            AppFormatters.formatCurrency(
                              totalIncome,
                              symbol: settings.currencySymbol,
                            ),
                            style: TextStyle(
                              color: isDark
                                  ? const Color(0xFF34D399)
                                  : AppColors.income,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.income.withAlpha(38),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${savingsRate >= 0 ? '+' : ''}${savingsRate.toStringAsFixed(0)}%',
                              style: TextStyle(
                                color: isDark
                                    ? const Color(0xFF6EE7B7)
                                    : AppColors.income,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${isBn ? 'ব্যয়' : 'Expenses'} ',
                            style: TextStyle(
                              color: mutedFg,
                              fontSize: 12.5,
                            ),
                          ),
                          Text(
                            AppFormatters.formatCurrency(
                              totalExpense,
                              symbol: settings.currencySymbol,
                            ),
                            style: TextStyle(
                              color: isDark
                                  ? const Color(0xFFFCA5A5)
                                  : AppColors.expense,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [FontFeature.tabularFigures()],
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
            ),

            if (_activeTab == _LedgerTab.categories) ...[
              const SizedBox(height: 10),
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
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
              child: Row(
                children: [
                  Text(
                    isBn ? 'লেনদেন তালিকা' : 'Transactions',
                    style: TextStyle(
                      color: fgColor,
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
                      color: cardBg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: cardBorder),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(isDark ? 65 : 18),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      '${filtered.length} ${isBn ? 'টি' : 'items'}',
                      style: TextStyle(
                        color: mutedFg,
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
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        strings.noTransactionsTitle,
                        style: TextStyle(
                          color: mutedFg,
                          fontSize: 14,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => Divider(
                        color: isDark
                            ? Colors.white.withAlpha(16)
                            : AppColors.lightBorder,
                      ),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        final cat = AppCategories.byId(
                          item.categoryId,
                          item.mode,
                          item.type,
                        );
                        final isExpense = item.type == TransactionType.expense;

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
                                    textColor: AppColors.indigoLight,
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
                                          ? Colors.white.withAlpha(16)
                                          : cat.color.withAlpha(28),
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withAlpha(isDark ? 55 : 16),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      cat.icon,
                                      color: isDark
                                          ? Colors.white.withAlpha(220)
                                          : cat.color,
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
                                            color: fgColor,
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
                                            color: mutedFg,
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
                                      color: isExpense
                                          ? (isDark
                                              ? Colors.white.withAlpha(235)
                                              : AppColors.expense)
                                          : (isDark
                                              ? const Color(0xFF34D399)
                                              : AppColors.income),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.indigoGlow : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.indigoGlow.withAlpha(95),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? Colors.white
                : (isDark
                    ? Colors.white.withAlpha(155)
                    : scheme.onSurface.withAlpha(165)),
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
