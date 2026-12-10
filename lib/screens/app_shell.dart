import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n/app_strings.dart';
import '../models/finance_mode.dart';
import '../state/finance_controller.dart';
import 'analytics_screen.dart';
import 'entry_sheet.dart';
import 'home_screen.dart';
import 'ledger_screen.dart';
import 'settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.controller,
  });

  final FinanceController controller;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tabIndex = 0;

  Future<void> _openBudgetDialog(FinanceMode mode) async {
    final strings = AppStrings(widget.controller.settings.isBengali);
    final current = widget.controller.settings.budgetFor(mode);
    final textCtrl = TextEditingController(
      text: current.toStringAsFixed(0),
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${strings.editBudget} (${strings.modeLabel(mode)})'),
        content: TextField(
          controller: textCtrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            prefixText: '${widget.controller.settings.currencySymbol} ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () {
              final value = double.tryParse(textCtrl.text.trim());
              if (value != null && value >= 0) {
                widget.controller.setMonthlyBudget(mode, value);
              }
              Navigator.of(dialogContext).pop();
            },
            child: Text(strings.confirm),
          ),
        ],
      ),
    );
    textCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.controller.settings.isBengali);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: [
          HomeScreen(
            controller: widget.controller,
            onSeeAllLedger: () => setState(() => _tabIndex = 1),
            onOpenBudgetEditor: _openBudgetDialog,
          ),
          LedgerScreen(controller: widget.controller),
          AnalyticsScreen(controller: widget.controller),
          SettingsScreen(
            controller: widget.controller,
            onEditBudget: _openBudgetDialog,
          ),
        ],
      ),
      floatingActionButton: _tabIndex < 3
          ? FloatingActionButton.extended(
              onPressed: () => showTransactionEntrySheet(
                context,
                controller: widget.controller,
              ),
              backgroundColor: scheme.primary,
              foregroundColor: Colors.white,
              elevation: 2,
              icon: const Icon(Icons.add_rounded),
              label: Text(
                strings.quickAdd,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: scheme.outline, width: 1)),
        ),
        child: NavigationBar(
          selectedIndex: _tabIndex,
          backgroundColor: scheme.surface,
          indicatorColor: scheme.primary.withAlpha(32),
          elevation: 0,
          onDestinationSelected: (index) {
            HapticFeedback.selectionClick();
            setState(() => _tabIndex = index);
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.space_dashboard_outlined),
              selectedIcon: Icon(Icons.space_dashboard, color: scheme.primary),
              label: strings.navDashboard,
            ),
            NavigationDestination(
              icon: const Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long, color: scheme.primary),
              label: strings.navLedger,
            ),
            NavigationDestination(
              icon: const Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights, color: scheme.primary),
              label: strings.navAnalytics,
            ),
            NavigationDestination(
              icon: const Icon(Icons.tune_outlined),
              selectedIcon: Icon(Icons.tune, color: scheme.primary),
              label: strings.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}
