import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../state/finance_controller.dart';
import '../widgets/app_sidebar.dart';
import '../widgets/ocean_glass_backdrop.dart';
import 'analytics_screen.dart';
import 'checklist_screen.dart';
import 'dues_screen.dart';
import 'entry_sheet.dart';
import 'home_screen.dart';
import 'ledger_screen.dart';
import 'savings_goals_screen.dart';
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

class _AppShellState extends State<AppShell>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  AnimationController? _tabController;
  Animation<double>? _curvedTabAnim;
  int _tabIndex = 0;
  int _previousTabIndex = 0;
  double _slideDirection = 1.0;

  Animation<double> _ensureTabAnimation() {
    var ctrl = _tabController;
    if (ctrl == null) {
      ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 280),
        value: 1.0,
      )..addStatusListener((status) {
          if (status == AnimationStatus.completed && mounted) {
            if (_previousTabIndex != _tabIndex) {
              setState(() => _previousTabIndex = _tabIndex);
            }
          }
        });
      _tabController = ctrl;
    }
    return _curvedTabAnim ??= CurvedAnimation(
      parent: ctrl,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void initState() {
    super.initState();
    _ensureTabAnimation();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    final tabAnim = _ensureTabAnimation();
    final strings = AppStrings(widget.controller.settings.isBengali);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pages = <Widget>[
      HomeScreen(
        controller: widget.controller,
        onOpenLedger: () => _selectTab(1),
        onOpenAnalytics: () => _selectTab(2),
        onOpenChecklist: () => _selectTab(5),
        onOpenDues: () => _selectTab(4),
        onOpenGoals: () => _selectTab(6),
        onOpenDrawer: _openDrawer,
      ),
      LedgerScreen(
        controller: widget.controller,
        onOpenDrawer: _openDrawer,
        onBack: () => _selectTab(0),
      ),
      AnalyticsScreen(
        controller: widget.controller,
        onOpenDrawer: _openDrawer,
        onBack: () => _selectTab(0),
      ),
      SettingsScreen(
        controller: widget.controller,
        onOpenDrawer: _openDrawer,
        onBack: () => _selectTab(0),
      ),
      DuesScreen(
        controller: widget.controller,
        onOpenDrawer: _openDrawer,
        onBack: () => _selectTab(0),
      ),
      ChecklistScreen(
        controller: widget.controller,
        onOpenDrawer: _openDrawer,
        onBack: () => _selectTab(0),
      ),
      SavingsGoalsScreen(
        controller: widget.controller,
        onOpenDrawer: _openDrawer,
        onOpenDues: () => _selectTab(4),
        onBack: () => _selectTab(0),
      ),
    ];

    return PopScope(
      canPop: _tabIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _tabIndex != 0) {
          _selectTab(0);
        }
      },
      child: Scaffold(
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
      body: Stack(
        fit: StackFit.expand,
        children: List.generate(pages.length, (i) {
          final isCurrent = i == _tabIndex;
          final isTransitioning =
              _previousTabIndex != _tabIndex && tabAnim.value < 1.0;
          final isOutgoing = isTransitioning && i == _previousTabIndex;
          final pageChild = RepaintBoundary(child: pages[i]);

          if (!isCurrent && !isOutgoing) {
            return Offstage(
              offstage: true,
              child: TickerMode(
                enabled: false,
                child: IgnorePointer(
                  ignoring: true,
                  child: pageChild,
                ),
              ),
            );
          }

          return TickerMode(
            enabled: isCurrent,
            child: IgnorePointer(
              ignoring: !isCurrent,
              child: AnimatedBuilder(
                animation: tabAnim,
                child: pageChild,
                builder: (context, cachedChild) {
                  final t = tabAnim.value.clamp(0.0, 1.0);
                  final activeTransition = _previousTabIndex != _tabIndex && t < 1.0;
                  if (!activeTransition) {
                    return isCurrent ? cachedChild! : const SizedBox.shrink();
                  }
                  if (isCurrent) {
                    return Opacity(
                      opacity: t,
                      child: Transform.translate(
                        offset: Offset((1 - t) * 24 * _slideDirection, 0),
                        child: Transform.scale(
                          scale: 0.985 + (0.015 * t),
                          child: cachedChild,
                        ),
                      ),
                    );
                  }
                  return Opacity(
                    opacity: 1 - t,
                    child: Transform.translate(
                      offset: Offset(-t * 16 * _slideDirection, 0),
                      child: Transform.scale(
                        scale: 1.0 - (0.015 * t),
                        child: cachedChild,
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        }),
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
                // Frosted glass pill dock
                SizedBox(
                  height: 60,
                  child: FrostedGlassPanel(
                    borderRadius: 24,
                    blurSigma: 18,
                    enableBlur: true,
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
                              AppColors.sageAqua,
                              AppColors.slateTeal,
                            ],
                          ),
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkBg
                                : AppColors.iceWhite,
                            width: 3.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.slateTeal.withAlpha(145),
                              blurRadius: 22,
                              spreadRadius: 1,
                              offset: const Offset(0, 8),
                            ),
                            BoxShadow(
                              color: Colors.black.withAlpha(75),
                              blurRadius: 14,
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
    ),
    );
  }

  void _selectTab(int index) {
    HapticFeedback.selectionClick();
    if (_tabIndex == index) return;
    setState(() {
      _previousTabIndex = _tabIndex;
      _slideDirection = index > _tabIndex ? 1.0 : -1.0;
      _tabIndex = index;
    });
    _ensureTabAnimation();
    _tabController?.forward(from: 0.0);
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
        selected ? scheme.primary : scheme.onSurface.withAlpha(135);

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: selected
                    ? scheme.primary.withAlpha(24)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: AnimatedScale(
                scale: selected ? 1.1 : 1.0,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                child: Icon(icon, size: 22, color: color),
              ),
            ),
            const SizedBox(height: 2),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: selected ? 16 : 0,
              height: selected ? 3.5 : 0,
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
