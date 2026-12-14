import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../models/finance_mode.dart';
import '../state/finance_controller.dart';
import '../widgets/app_sidebar.dart';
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
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _tabIndex = 0;

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barBg = isDark ? AppColors.darkSurface : const Color(0xFFF6F7FC);

    return Scaffold(
      key: _scaffoldKey,
      extendBody: true,
      drawer: AppSidebar(
        controller: widget.controller,
        activeTabIndex: _tabIndex,
        onSelectTab: _selectTab,
        onQuickEntry: () => showTransactionEntrySheet(
          context,
          controller: widget.controller,
        ),
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          HomeScreen(
            controller: widget.controller,
            onSeeAllLedger: () => _selectTab(1),
            onOpenBudgetEditor: _openBudgetDialog,
            onOpenDrawer: _openDrawer,
          ),
          LedgerScreen(
            controller: widget.controller,
            onOpenDrawer: _openDrawer,
          ),
          AnalyticsScreen(
            controller: widget.controller,
            onOpenDrawer: _openDrawer,
          ),
          SettingsScreen(
            controller: widget.controller,
            onEditBudget: _openBudgetDialog,
            onOpenDrawer: _openDrawer,
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: SizedBox(
            height: 74,
            child: Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                // Frosted pill dock
                Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: barBg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkBorder
                          : Colors.white.withAlpha(240),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isDark
                            ? Colors.black.withAlpha(135)
                            : AppColors.lavenderShadowDark.withAlpha(215),
                        blurRadius: 24,
                        spreadRadius: 1,
                        offset: const Offset(0, 10),
                      ),
                      BoxShadow(
                        color: AppColors.indigoGlow.withAlpha(isDark ? 30 : 20),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _NavIconDot(
                          icon: Icons.home_rounded,
                          tooltip: strings.navDashboard,
                          selected: _tabIndex == 0,
                          onTap: () => _selectTab(0),
                        ),
                      ),
                      Expanded(
                        child: _NavIconDot(
                          icon: Icons.bar_chart_rounded,
                          tooltip: strings.navLedger,
                          selected: _tabIndex == 1,
                          onTap: () => _selectTab(1),
                        ),
                      ),
                      const SizedBox(width: 68),
                      Expanded(
                        child: _NavIconDot(
                          icon: Icons.analytics_outlined,
                          tooltip: strings.navAnalytics,
                          selected: _tabIndex == 2,
                          onTap: () => _selectTab(2),
                        ),
                      ),
                      Expanded(
                        child: _NavIconDot(
                          icon: Icons.settings_outlined,
                          tooltip: strings.navSettings,
                          selected: _tabIndex == 3,
                          onTap: () => _selectTab(3),
                        ),
                      ),
                    ],
                  ),
                ),

                // Raised circular glowing "+" Quick Entry button
                Positioned(
                  top: 0,
                  child: Semantics(
                    button: true,
                    label: strings.quickAdd,
                    child: GestureDetector(
                      key: const ValueKey('quick_entry_fab'),
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        showTransactionEntrySheet(
                          context,
                          controller: widget.controller,
                        );
                      },
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF6B7BFF),
                              Color(0xFF4B56D8),
                            ],
                          ),
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkBg
                                : AppColors.lavenderSheet,
                            width: 3.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.indigoGlow.withAlpha(155),
                              blurRadius: 20,
                              spreadRadius: 1,
                              offset: const Offset(0, 8),
                            ),
                            BoxShadow(
                              color: Colors.black.withAlpha(70),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _selectTab(int index) {
    if (_tabIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _tabIndex = index);
  }
}

class _NavIconDot extends StatelessWidget {
  const _NavIconDot({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color =
        selected ? AppColors.indigoGlow : scheme.onSurface.withAlpha(135);

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 23, color: color),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: selected ? 4 : 0,
              height: selected ? 4 : 0,
              decoration: const BoxDecoration(
                color: AppColors.indigoGlow,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
