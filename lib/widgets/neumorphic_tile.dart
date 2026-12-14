import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';

/// Soft raised rounded card with the metric icon + value inside the card
/// and its descriptive label below the card.
class NeumorphicTile extends StatelessWidget {
  const NeumorphicTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    final tileBg = isDark ? AppColors.darkSurface : AppColors.lavenderTile;

    return GestureDetector(
      onTap: onTap == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              onTap!();
            },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: double.infinity,
            height: 86,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              color: tileBg,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: selected
                    ? AppColors.indigoGlow
                    : (isDark
                        ? AppColors.darkBorder
                        : Colors.white.withAlpha(230)),
                width: selected ? 1.8 : 1.0,
              ),
              boxShadow: isDark
                  ? [
                      BoxShadow(
                        color: Colors.black.withAlpha(110),
                        blurRadius: 20,
                        offset: const Offset(0, 9),
                      ),
                      BoxShadow(
                        color: selected
                            ? AppColors.indigoGlow.withAlpha(85)
                            : AppColors.indigoGlow.withAlpha(20),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [
                      const BoxShadow(
                        color: AppColors.lavenderShadowLight,
                        blurRadius: 12,
                        offset: Offset(-5, -5),
                      ),
                      BoxShadow(
                        color: selected
                            ? AppColors.indigoGlow.withAlpha(75)
                            : AppColors.lavenderShadowDark.withAlpha(210),
                        blurRadius: 20,
                        spreadRadius: 1,
                        offset: const Offset(6, 9),
                      ),
                    ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        iconColor.withAlpha(42),
                        iconColor.withAlpha(18),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: [
                      BoxShadow(
                        color: iconColor.withAlpha(38),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: iconColor, size: 18),
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    subtitle,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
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
              color: scheme.onSurface.withAlpha(185),
            ),
          ),
        ],
      ),
    );
  }
}
