import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/finance_alert.dart';
import '../models/finance_mode.dart';
import '../models/transaction_item.dart';
import '../state/finance_controller.dart';
import '../widgets/minimal_card.dart';
import '../widgets/notification_bell_button.dart';
import '../widgets/taka_logo.dart';
import '../widgets/wave_curve_clipper.dart';
import 'entry_sheet.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenLedger,
    required this.onOpenAnalytics,
    required this.onOpenSettings,
    required this.onOpenDuesGoals,
    required this.onOpenDrawer,
  });

  final FinanceController controller;
  final VoidCallback onOpenLedger;
  final VoidCallback onOpenAnalytics;
  final VoidCallback onOpenSettings;
  final ValueChanged<int> onOpenDuesGoals;
  final VoidCallback onOpenDrawer;

  @override
  Widget build(BuildContext context) {
    final settings = controller.settings;
    final isBn = settings.isBengali;
    final strings = AppStrings(isBn);
    final mode = controller.activeMode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetColor = isDark ? AppColors.darkBg : AppColors.lavenderSheet;

    final currentBalance = controller.currentBalance();
    final income = controller.totalIncome();
    final expense = controller.totalExpense();
    final alerts = controller.activeAlerts(mode);

    return Container(
      color: sheetColor,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ---------------- UPPER OCEAN-TEAL HERO PANEL ----------------
                  Container(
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
                    // Header: Compact Logo + Greeting on Left + Alerts / Menu on Right
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 10, 14),
                      child: Row(
                        children: [
                          const TakaWalletLogo(size: 38),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              isBn
                                  ? 'হ্যালো, ${settings.userName}'
                                  : 'Hi, ${settings.userName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          NotificationBellButton(
                            count: controller.triggeredAlerts(mode).length,
                            iconColor: Colors.white.withAlpha(235),
                            tooltip: strings.alertsTitle,
                            onPressed: () => showAlertsSheet(
                              context,
                              controller: controller,
                              onOpenDues: () => onOpenDuesGoals(0),
                            ),
                          ),
                          IconButton(
                            onPressed: onOpenDrawer,
                            padding: const EdgeInsets.all(6),
                            constraints: const BoxConstraints(
                              minWidth: 38,
                              minHeight: 38,
                            ),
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

                    const SizedBox(height: 6),

                    // Current Balance + Right-Aligned Mode Swap Pill + Glass Stat Cards
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  isBn
                                      ? 'বর্তমান ব্যালেন্স · Current Balance'
                                      : 'Current Balance · চলতি ব্যালেন্স',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withAlpha(185),
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              GestureDetector(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  final nextIndex =
                                      (mode.index + 1) % FinanceMode.values.length;
                                  controller.setActiveMode(
                                    FinanceMode.values[nextIndex],
                                  );
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        AppColors.sageAqua,
                                        AppColors.slateTeal,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: AppColors.sageAqua.withAlpha(120),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            AppColors.sageAqua.withAlpha(75),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        strings.modeLabel(mode),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      const Icon(
                                        Icons.swap_horiz_rounded,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppFormatters.formatCurrency(
                              currentBalance,
                              symbol: settings.currencySymbol,
                            ),
                            style: TextStyle(
                              color: currentBalance < 0
                                  ? AppColors.blushPink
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
                                  iconColor: AppColors.incomeOnDark,
                                  amount: AppFormatters.formatCurrency(
                                    income,
                                    symbol: settings.currencySymbol,
                                  ),
                                  subtitle: isBn ? 'আয় / Income' : 'Income / আয়',
                                  emphasize: income > expense,
                                  subdued: expense > income,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _GlassStatBox(
                                  icon: Icons.arrow_downward_rounded,
                                  iconColor: AppColors.expenseOnDark,
                                  amount: AppFormatters.formatCurrency(
                                    expense,
                                    symbol: settings.currencySymbol,
                                  ),
                                  subtitle:
                                      isBn ? 'ব্যয় / Expense' : 'Expense / ব্যয়',
                                  emphasize: expense > income,
                                  subdued: income > expense,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Curvier S-Wave Divider into Ice-White sheet
                    WaveTransition(bottomColor: sheetColor, height: 64),
                  ],
                ),
              ),
            ),

                  // ---------------- LOWER SHEET (FULL-SCREEN QUICK GRID) ----------------
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 106),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (alerts.isNotEmpty) ...[
                          MinimalCard(
                            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                            borderColor: AppColors.expense.withAlpha(90),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.notifications_active_outlined,
                                      size: 16,
                                      color: AppColors.expense,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${strings.alertsTitle} (${alerts.length})',
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.expense,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ...alerts.map((alert) {
                                  final isCritical = alert.kind !=
                                      FinanceAlertKind.upcomingPayable;
                                  final accent = isCritical
                                      ? AppColors.expense
                                      : AppColors.indigoGlow;
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(10),
                                      onTap: alert.dueItem != null
                                          ? () => onOpenDuesGoals(0)
                                          : null,
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 6,
                                            height: 6,
                                            decoration: BoxDecoration(
                                              color: accent,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  alert.title,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                Text(
                                                  alert.subtitle,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: accent,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            visualDensity:
                                                VisualDensity.compact,
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(
                                              minWidth: 28,
                                              minHeight: 28,
                                            ),
                                            onPressed: () => controller
                                                .dismissAlert(alert.id),
                                            icon: Icon(
                                              Icons.close_rounded,
                                              size: 16,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurface
                                                  .withAlpha(135),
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
                          const SizedBox(height: 16),
                        ],

                        // Circular Neumorphic Quick-Action Grid (3 icons per row, 3x3)
                        GridView(
                          padding: const EdgeInsets.only(top: 6),
                          clipBehavior: Clip.none,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 12,
                            mainAxisExtent: 104,
                          ),
                          children: [
                            _QuickSectionCard(
                              icon: Icons.south_west_rounded,
                              title: strings.addIncomeShort,
                              onTap: () => showTransactionEntrySheet(
                                context,
                                controller: controller,
                                initialType: TransactionType.income,
                              ),
                            ),
                            _QuickSectionCard(
                              icon: Icons.north_east_rounded,
                              title: strings.addExpenseShort,
                              onTap: () => showTransactionEntrySheet(
                                context,
                                controller: controller,
                                initialType: TransactionType.expense,
                              ),
                            ),
                            _QuickSectionCard(
                              icon: Icons.savings_outlined,
                              title: strings.goalsTitle,
                              onTap: () => onOpenDuesGoals(1),
                            ),
                            _QuickSectionCard(
                              icon: Icons.handshake_outlined,
                              title: strings.duesTitle,
                              onTap: () => onOpenDuesGoals(0),
                            ),
                            _QuickSectionCard(
                              icon: Icons.notifications_none_rounded,
                              title: strings.alertsTitle,
                              showDot:
                                  controller.triggeredAlerts(mode).isNotEmpty,
                              onTap: () => showAlertsSheet(
                                context,
                                controller: controller,
                                onOpenDues: () => onOpenDuesGoals(0),
                              ),
                            ),
                            _QuickSectionCard(
                              icon: Icons.pie_chart_outline_rounded,
                              title: strings.navAnalytics,
                              onTap: onOpenAnalytics,
                            ),
                            _QuickSectionCard(
                              icon: Icons.receipt_long_outlined,
                              title: strings.navLedger,
                              onTap: onOpenLedger,
                            ),
                            _QuickSectionCard(
                              icon: Icons.cloud_download_outlined,
                              title: strings.backupShort,
                              onTap: () => showBackupOptionsSheet(
                                context,
                                controller: controller,
                              ),
                            ),
                            _QuickSectionCard(
                              icon: Icons.tune_rounded,
                              title: strings.navSettings,
                              onTap: onOpenSettings,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _QuickSectionCard extends StatelessWidget {
  const _QuickSectionCard({
    required this.icon,
    required this.title,
    required this.onTap,
    this.showDot = false,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? const [
                            AppColors.darkSurfaceElevated,
                            AppColors.darkSurface,
                          ]
                        : const [
                            Color(0xFFFFFFFF),
                            Color(0xFFE9EFF5),
                          ],
                  ),
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkBorder
                        : Colors.white.withAlpha(220),
                    width: 1.2,
                  ),
                  boxShadow: isDark
                      ? [
                          BoxShadow(
                            color: Colors.white.withAlpha(16),
                            blurRadius: 12,
                            offset: const Offset(-5, -5),
                          ),
                          BoxShadow(
                            color: Colors.black.withAlpha(165),
                            blurRadius: 22,
                            spreadRadius: 1,
                            offset: const Offset(8, 11),
                          ),
                          BoxShadow(
                            color: Colors.black.withAlpha(135),
                            blurRadius: 8,
                            offset: const Offset(3, 4),
                          ),
                        ]
                      : [
                          const BoxShadow(
                            color: AppColors.lavenderShadowLight,
                            blurRadius: 14,
                            spreadRadius: 1,
                            offset: Offset(-6, -6),
                          ),
                          BoxShadow(
                            color: AppColors.midnightTop.withAlpha(48),
                            blurRadius: 20,
                            spreadRadius: 1,
                            offset: const Offset(8, 10),
                          ),
                          BoxShadow(
                            color: AppColors.midnightTop.withAlpha(32),
                            blurRadius: 8,
                            offset: const Offset(3, 4),
                          ),
                        ],
                ),
                child: Center(
                  child: Icon(
                    icon,
                    size: 25,
                    color: scheme.onSurface.withAlpha(195),
                  ),
                ),
              ),
              if (showDot)
                Positioned(
                  right: 2,
                  top: 2,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      color: AppColors.expense,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.15,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface.withAlpha(220),
            ),
          ),
        ],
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
    this.emphasize = false,
    this.subdued = false,
  });

  final IconData icon;
  final Color iconColor;
  final String amount;
  final String subtitle;
  final bool emphasize;
  final bool subdued;

  @override
  Widget build(BuildContext context) {
    final amountWeight = emphasize
        ? FontWeight.w900
        : (subdued ? FontWeight.w500 : FontWeight.w700);
    final amountSize = emphasize ? 18.0 : (subdued ? 15.5 : 16.5);
    final amountColor =
        subdued ? Colors.white.withAlpha(205) : Colors.white;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(emphasize ? 20 : 14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withAlpha(emphasize ? 44 : 24),
        ),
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
                  style: TextStyle(
                    color: amountColor,
                    fontSize: amountSize,
                    fontWeight: amountWeight,
                    fontFeatures: const [FontFeature.tabularFigures()],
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
