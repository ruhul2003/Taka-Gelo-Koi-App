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
import '../widgets/ocean_glass_backdrop.dart';
import '../widgets/taka_logo.dart';
import 'entry_sheet.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenLedger,
    required this.onOpenAnalytics,
    required this.onOpenChecklist,
    required this.onOpenDuesGoals,
    required this.onOpenDrawer,
  });

  final FinanceController controller;
  final VoidCallback onOpenLedger;
  final VoidCallback onOpenAnalytics;
  final VoidCallback onOpenChecklist;
  final ValueChanged<int> onOpenDuesGoals;
  final VoidCallback onOpenDrawer;

  @override
  Widget build(BuildContext context) {
    final settings = controller.settings;
    final isBn = settings.isBengali;
    final strings = AppStrings(isBn);
    final mode = controller.activeMode;
    final scheme = Theme.of(context).colorScheme;

    final currentBalance = controller.currentBalance();
    final income = controller.totalIncome();
    final expense = controller.totalExpense();
    final alerts = controller.activeAlerts(mode);
    final totalFlow = income + expense;
    final incomeRatio = totalFlow > 0 ? (income / totalFlow).clamp(0.06, 0.94) : 0.5;
    final ratePercent = mode == FinanceMode.business
        ? controller.profitMarginPercent()
        : controller.savingsRatePercent();

    return OceanGlassBackdrop(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header: Logo + Greeting on Left + Frosted Bell & Menu on Right
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 10, 14, 14),
                      child: Row(
                        children: [
                          const TakaWalletLogo(size: 38),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isBn
                                      ? 'হ্যালো, ${settings.userName}'
                                      : 'Hi, ${settings.userName}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: scheme.onSurface,
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                Text(
                                  strings.modeFullTitle(mode),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: scheme.primary,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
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
                                onOpenDues: () => onOpenDuesGoals(0),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GlassIconButtonBox(
                            child: IconButton(
                              onPressed: onOpenDrawer,
                              padding: const EdgeInsets.all(6),
                              constraints: const BoxConstraints(
                                minWidth: 38,
                                minHeight: 38,
                              ),
                              tooltip: isBn ? 'মেনু' : 'Menu',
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

                    // Frosted Glass Wallet Card
                    FrostedGlassPanel(
                      useDarkHeroTint: true,
                      borderRadius: 24,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                      child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 220),
                                  switchInCurve: Curves.easeOutCubic,
                                  switchOutCurve: Curves.easeInCubic,
                                  child: Column(
                                    key: ValueKey(mode),
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            isBn
                                                ? 'বর্তমান ব্যালেন্স · Current Balance'
                                                : 'Current Balance · চলতি ব্যালেন্স',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: Colors.white.withAlpha(195),
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        GestureDetector(
                                          onTap: () {
                                            HapticFeedback.selectionClick();
                                            final nextIndex = (mode.index + 1) %
                                                FinanceMode.values.length;
                                            controller.setActiveMode(
                                              FinanceMode.values[nextIndex],
                                            );
                                          },
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 180),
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
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                              border: Border.all(
                                                color: AppColors.sageAqua
                                                    .withAlpha(140),
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: AppColors.sageAqua
                                                      .withAlpha(85),
                                                  blurRadius: 12,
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
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                const SizedBox(width: 5),
                                                const Icon(
                                                  Icons.swap_horiz_rounded,
                                                  size: 15,
                                                  color: Colors.white,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            AppFormatters.formatCurrency(
                                              currentBalance,
                                              symbol: settings.currencySymbol,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: currentBalance < 0
                                                  ? AppColors.blushPink
                                                  : Colors.white,
                                              fontSize: 34,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: -0.8,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        ),
                                        if (income > 0) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 9,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: (ratePercent >= 0
                                                      ? AppColors.incomeOnDark
                                                      : AppColors.expenseOnDark)
                                                  .withAlpha(36),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                              border: Border.all(
                                                color: (ratePercent >= 0
                                                        ? AppColors.incomeOnDark
                                                        : AppColors
                                                            .expenseOnDark)
                                                    .withAlpha(90),
                                              ),
                                            ),
                                            child: Text(
                                              '${ratePercent >= 0 ? '+' : ''}${ratePercent.toStringAsFixed(0)}%',
                                              style: TextStyle(
                                                color: ratePercent >= 0
                                                    ? AppColors.incomeOnDark
                                                    : AppColors.expenseOnDark,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w800,
                                                fontFeatures: const [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 12),

                                    // Dual-tone Cashflow Split Bar
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: SizedBox(
                                        height: 5,
                                        child: totalFlow <= 0
                                            ? Container(
                                                color:
                                                    Colors.white.withAlpha(28),
                                              )
                                            : Row(
                                                children: [
                                                  Expanded(
                                                    flex: (incomeRatio * 1000)
                                                        .round(),
                                                    child: Container(
                                                      color: AppColors
                                                          .incomeOnDark,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 2),
                                                  Expanded(
                                                    flex: ((1 - incomeRatio) *
                                                            1000)
                                                        .round(),
                                                    child: Container(
                                                      color: AppColors
                                                          .expenseOnDark,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),

                                    // 2 Tinted Glass Stat Cards (Income / আয় & Expense / ব্যয়)
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _GlassStatBox(
                                            icon: Icons.arrow_upward_rounded,
                                            iconColor: AppColors.incomeOnDark,
                                            amount:
                                                AppFormatters.formatCurrency(
                                              income,
                                              symbol: settings.currencySymbol,
                                            ),
                                            subtitle: isBn
                                                ? 'আয় / Income'
                                                : 'Income / আয়',
                                            emphasize: income > expense,
                                            subdued: expense > income,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: _GlassStatBox(
                                            icon: Icons.arrow_downward_rounded,
                                            iconColor: AppColors.expenseOnDark,
                                            amount:
                                                AppFormatters.formatCurrency(
                                              expense,
                                              symbol: settings.currencySymbol,
                                            ),
                                            subtitle: isBn
                                                ? 'ব্যয় / Expense'
                                                : 'Expense / ব্যয়',
                                            emphasize: expense > income,
                                            subdued: income > expense,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),

                  // ---------------- LOWER FROSTED QUICK GRID ----------------
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 22, 16, 106),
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
                              icon: Icons.checklist_rounded,
                              title: strings.checklistTitle,
                              onTap: onOpenChecklist,
                            ),
                          ],
                        ),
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
    );
  }
}

class _QuickSectionCard extends StatefulWidget {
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
  State<_QuickSectionCard> createState() => _QuickSectionCardState();
}

class _QuickSectionCardState extends State<_QuickSectionCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onTap();
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _pressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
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
                          ? [
                              Colors.white.withAlpha(24),
                              Colors.white.withAlpha(10),
                            ]
                          : [
                              Colors.white.withAlpha(225),
                              Colors.white.withAlpha(160),
                            ],
                    ),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withAlpha(38)
                          : Colors.white.withAlpha(240),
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
                      widget.icon,
                      size: 25,
                      color: scheme.onSurface.withAlpha(195),
                    ),
                  ),
                ),
                if (widget.showDot)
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
              widget.title,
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
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            iconColor.withAlpha(emphasize ? 34 : 20),
            Colors.white.withAlpha(emphasize ? 16 : 8),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: iconColor.withAlpha(emphasize ? 95 : 42),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconColor.withAlpha(52),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: iconColor.withAlpha(45),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, size: 17, color: iconColor),
          ),
          const SizedBox(width: 9),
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
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withAlpha(175),
                    fontSize: 11.5,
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
