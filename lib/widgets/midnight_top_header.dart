import 'package:flutter/material.dart';

import 'notification_bell_button.dart';
import 'ocean_glass_backdrop.dart';

/// Top header for sub-pages with optional back button, page title, theme toggle, alerts, and menu.
class MidnightTopHeader extends StatelessWidget {
  const MidnightTopHeader({
    super.key,
    required this.userName,
    required this.isBengali,
    required this.onDarkBackground,
    this.title,
    this.alertCount = 0,
    this.onOpenAlerts,
    this.onToggleTheme,
    this.onBack,
    this.onOpenDrawer,
  });

  final String userName;
  final bool isBengali;
  final bool onDarkBackground;
  final String? title;
  final int alertCount;
  final VoidCallback? onOpenAlerts;
  final VoidCallback? onToggleTheme;
  final VoidCallback? onBack;
  final VoidCallback? onOpenDrawer;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fgColor = onDarkBackground ? Colors.white : scheme.onSurface;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 10, 10),
      child: Row(
        children: [
          if (onBack != null) ...[
            GlassIconButtonBox(
              child: IconButton(
                onPressed: onBack,
                padding: const EdgeInsets.all(6),
                constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
                tooltip: isBengali ? 'ফিরে যান' : 'Back',
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18,
                  color: fgColor,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              title ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fgColor,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(width: 6),
          if (onToggleTheme != null)
            GlassIconButtonBox(
              child: IconButton(
                onPressed: onToggleTheme,
                padding: const EdgeInsets.all(6),
                constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
                icon: Icon(
                  Theme.of(context).brightness == Brightness.dark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  size: 20,
                  color: fgColor,
                ),
              ),
            ),
          if (onToggleTheme != null &&
              (onOpenAlerts != null || onOpenDrawer != null))
            const SizedBox(width: 8),
          if (onOpenAlerts != null)
            GlassIconButtonBox(
              child: NotificationBellButton(
                count: alertCount,
                iconColor: fgColor,
                onPressed: onOpenAlerts!,
              ),
            ),
          if (onOpenAlerts != null && onOpenDrawer != null)
            const SizedBox(width: 8),
          if (onOpenDrawer != null)
            GlassIconButtonBox(
              child: IconButton(
                onPressed: onOpenDrawer,
                padding: const EdgeInsets.all(6),
                constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
                icon: Icon(
                  Icons.menu_rounded,
                  size: 22,
                  color: fgColor,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
