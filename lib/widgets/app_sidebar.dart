import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/app_settings.dart';
import '../models/finance_mode.dart';
import '../state/finance_controller.dart';
import 'ocean_glass_backdrop.dart';
import 'taka_logo.dart';

class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.controller,
    required this.activeTabIndex,
    required this.onSelectTab,
    required this.onQuickEntry,
  });

  final FinanceController controller;
  final int activeTabIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onQuickEntry;

  @override
  Widget build(BuildContext context) {
    final settings = controller.settings;
    final isBn = settings.isBengali;
    final strings = AppStrings(isBn);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final overallBalance = controller.overallCurrentBalance();

    return Drawer(
      backgroundColor: Colors.transparent,
      child: OceanGlassBackdrop(
        child: Column(
          children: [
          // Ocean-Teal Brand Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: AppColors.heroGradient(isDark),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const TakaWalletLogo(size: 46),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Taka Gelo Koi',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              settings.userName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withAlpha(165),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${strings.allModesBalance} · ${strings.currentBalance}',
                    style: TextStyle(
                      color: Colors.white.withAlpha(155),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    AppFormatters.formatCurrency(
                      overallBalance,
                      symbol: settings.currencySymbol,
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              children: [
                _SidebarNavTile(
                  icon: Icons.home_rounded,
                  label: strings.navDashboard,
                  selected: activeTabIndex == 0,
                  onTap: () {
                    Navigator.of(context).pop();
                    onSelectTab(0);
                  },
                ),
                _SidebarNavTile(
                  icon: Icons.bar_chart_rounded,
                  label: strings.navLedger,
                  selected: activeTabIndex == 1,
                  onTap: () {
                    Navigator.of(context).pop();
                    onSelectTab(1);
                  },
                ),
                _SidebarNavTile(
                  icon: Icons.analytics_outlined,
                  label: strings.navAnalytics,
                  selected: activeTabIndex == 2,
                  onTap: () {
                    Navigator.of(context).pop();
                    onSelectTab(2);
                  },
                ),
                _SidebarNavTile(
                  icon: Icons.handshake_outlined,
                  label: strings.duesTitle,
                  selected: activeTabIndex == 4,
                  onTap: () {
                    Navigator.of(context).pop();
                    onSelectTab(4);
                  },
                ),
                _SidebarNavTile(
                  icon: Icons.savings_outlined,
                  label: strings.goalsTitle,
                  selected: activeTabIndex == 6,
                  onTap: () {
                    Navigator.of(context).pop();
                    onSelectTab(6);
                  },
                ),
                _SidebarNavTile(
                  icon: Icons.checklist_rounded,
                  label: strings.checklistTitle,
                  selected: activeTabIndex == 5,
                  onTap: () {
                    Navigator.of(context).pop();
                    onSelectTab(5);
                  },
                ),
                _SidebarNavTile(
                  icon: Icons.settings_outlined,
                  label: strings.navSettings,
                  selected: activeTabIndex == 3,
                  onTap: () {
                    Navigator.of(context).pop();
                    onSelectTab(3);
                  },
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                  child: Divider(),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 10, bottom: 6),
                  child: Text(
                    isBn ? 'ফাইন্যান্স মোড' : 'FINANCE MODE',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                      color: scheme.onSurface.withAlpha(140),
                    ),
                  ),
                ),
                ...FinanceMode.values.map((mode) {
                  final selected = controller.activeMode == mode;
                  final icon = switch (mode) {
                    FinanceMode.daily => Icons.calendar_today_outlined,
                    FinanceMode.business => Icons.storefront_outlined,
                    FinanceMode.study => Icons.school_outlined,
                  };
                  return _SidebarNavTile(
                    icon: icon,
                    label: strings.modeFullTitle(mode),
                    selected: selected,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      controller.setActiveMode(mode);
                      Navigator.of(context).pop();
                    },
                  );
                }),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                  child: Divider(),
                ),
                ListTile(
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  leading: Icon(
                    isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                  ),
                  title: Text(
                    strings.themeMode,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primary.withAlpha(32),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isDark ? strings.themeDark : strings.themeLight,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  onTap: () {
                    controller.setThemeChoice(
                      isDark ? AppThemeChoice.light : AppThemeChoice.dark,
                    );
                  },
                ),
                ListTile(
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  leading: const Icon(Icons.translate_rounded),
                  title: Text(
                    isBn ? 'Switch to English' : 'বাংলায় দেখুন',
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primary.withAlpha(32),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isBn ? 'বাং' : 'EN',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  onTap: () {
                    controller.setLanguage(
                      isBn ? AppLanguage.en : AppLanguage.bn,
                    );
                  },
                ),
                ListTile(
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  leading: const Icon(Icons.logout_rounded),
                  title: Text(
                    strings.signOutLabel,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(context).pop();
                    controller.signOut();
                  },
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  onQuickEntry();
                },
                icon: const Icon(Icons.add_rounded),
                label: Text(
                  strings.quickAdd,
                  style: const TextStyle(fontSize: 15),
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

class _SidebarNavTile extends StatelessWidget {
  const _SidebarNavTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        dense: true,
        visualDensity: VisualDensity.compact,
        selected: selected,
        selectedTileColor: scheme.primary.withAlpha(28),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        leading: Icon(
          icon,
          color: selected
              ? scheme.primary
              : scheme.onSurface.withAlpha(175),
        ),
        title: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 15,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: selected ? scheme.primary : scheme.onSurface,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
