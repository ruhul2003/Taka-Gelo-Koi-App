import 'package:flutter/material.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/finance_mode.dart';
import '../models/transaction_item.dart';
import '../state/finance_controller.dart';
import '../widgets/minimal_card.dart';
import '../widgets/mode_switcher.dart';
import '../widgets/transaction_tile.dart';
import 'entry_sheet.dart';

class LedgerScreen extends StatefulWidget {
  const LedgerScreen({
    super.key,
    required this.controller,
  });

  final FinanceController controller;

  @override
  State<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends State<LedgerScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  TransactionType? _typeFilter;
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
    final scheme = Theme.of(context).colorScheme;
    final mode = controller.activeMode;

    final filtered = controller.transactionsForMode().where((item) {
      if (_typeFilter != null && item.type != _typeFilter) return false;
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        final matchesTitle = item.title.toLowerCase().contains(q);
        final matchesNote = item.note.toLowerCase().contains(q);
        final matchesParty = item.counterparty.toLowerCase().contains(q);
        if (!matchesTitle && !matchesNote && !matchesParty) return false;
      }
      return true;
    }).toList();

    final netTotal = filtered.fold<double>(
      0.0,
      (sum, item) =>
          item.type == TransactionType.income ? sum + item.amount : sum - item.amount,
    );

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.navLedger,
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
                const SizedBox(height: 12),
                TextField(
                  controller: _searchCtrl,
                  onChanged: (value) => setState(() => _query = value.trim()),
                  decoration: InputDecoration(
                    hintText: strings.searchHint,
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: Text(strings.all),
                        selected: _typeFilter == null,
                        visualDensity: VisualDensity.compact,
                        onSelected: (_) => setState(() => _typeFilter = null),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(strings.income),
                        selected: _typeFilter == TransactionType.income,
                        visualDensity: VisualDensity.compact,
                        onSelected: (_) =>
                            setState(() => _typeFilter = TransactionType.income),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(strings.expense),
                        selected: _typeFilter == TransactionType.expense,
                        visualDensity: VisualDensity.compact,
                        onSelected: (_) =>
                            setState(() => _typeFilter = TransactionType.expense),
                      ),
                      if (mode == FinanceMode.business) ...[
                        const SizedBox(width: 12),
                        ...BusinessFilter.values.map((filter) {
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
                        }),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: MinimalCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              borderRadius: 14,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${strings.entryCount}: ${filtered.length}',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: scheme.onSurface.withAlpha(170),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    AppFormatters.formatCurrency(
                      netTotal,
                      symbol: settings.currencySymbol,
                    ),
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: netTotal < 0 ? AppColors.expense : AppColors.income,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 38,
                            color: scheme.onSurface.withAlpha(110),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            strings.noTransactionsTitle,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            strings.noTransactionsSubtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: scheme.onSurface.withAlpha(150),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return TransactionTile(
                        item: item,
                        language: settings.language,
                        currencySymbol: settings.currencySymbol,
                        onTap: () => showTransactionEntrySheet(
                          context,
                          controller: controller,
                          existing: item,
                        ),
                        onDismissed: () {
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
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
