import 'package:flutter/material.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../models/finance_alert.dart';
import '../state/finance_controller.dart';
import 'ocean_glass_backdrop.dart';

class NotificationBellButton extends StatelessWidget {
  const NotificationBellButton({
    super.key,
    required this.count,
    required this.iconColor,
    required this.onPressed,
    this.tooltip,
  });

  final int count;
  final Color iconColor;
  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final hasAlerts = count > 0;
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      padding: const EdgeInsets.all(6),
      constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(
            hasAlerts
                ? Icons.notifications_active_outlined
                : Icons.notifications_none_rounded,
            color: iconColor,
            size: 22,
          ),
          if (hasAlerts)
            Positioned(
              right: -4,
              top: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                decoration: BoxDecoration(
                  color: AppColors.expense,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  count > 9 ? '9+' : '$count',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> showAlertsSheet(
  BuildContext context, {
  required FinanceController controller,
  VoidCallback? onOpenDues,
}) async {
  final strings = AppStrings(controller.settings.isBengali);
  final alerts = controller.triggeredAlerts();
  final scheme = Theme.of(context).colorScheme;
  final isDark = Theme.of(context).brightness == Brightness.dark;

  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: strings.alertsTitle,
    barrierColor: Colors.black.withAlpha(isDark ? 160 : 115),
    transitionDuration: const Duration(milliseconds: 230),
    pageBuilder: (dialogCtx, _, __) {
      final maxHeight = MediaQuery.sizeOf(dialogCtx).height * 0.7;

      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 420,
              maxHeight: maxHeight,
            ),
            child: Material(
              color: Colors.transparent,
              child: FrostedGlassPanel(
                borderRadius: 24,
                blurSigma: 18,
                enableBlur: true,
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.notifications_active_outlined,
                          size: 20,
                          color: alerts.isNotEmpty
                              ? AppColors.expense
                              : scheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${strings.alertsTitle}${alerts.isNotEmpty ? ' (${alerts.length})' : ''}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => Navigator.of(dialogCtx).pop(),
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (alerts.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                size: 34,
                                color: AppColors.income.withAlpha(200),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                strings.alertsEmptyTitle,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                strings.alertsEmptySubtitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: scheme.onSurface.withAlpha(155),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: alerts.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, index) {
                            final alert = alerts[index];
                            final isCritical =
                                alert.kind != FinanceAlertKind.upcomingPayable;
                            final accent = isCritical
                                ? AppColors.expense
                                : AppColors.indigoGlow;

                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white.withAlpha(16)
                                    : Colors.white.withAlpha(220),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: accent.withAlpha(75),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: accent.withAlpha(24),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      alert.kind ==
                                              FinanceAlertKind.lowBalance
                                          ? Icons
                                              .account_balance_wallet_outlined
                                          : Icons.event_available_outlined,
                                      size: 18,
                                      color: accent,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          alert.title,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          alert.subtitle,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: accent,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (alert.dueItem != null &&
                                      onOpenDues != null)
                                    TextButton(
                                      onPressed: () {
                                        Navigator.of(dialogCtx).pop();
                                        onOpenDues();
                                      },
                                      child: Text(strings.duesTitle),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (_, animation, __, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.9, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}
