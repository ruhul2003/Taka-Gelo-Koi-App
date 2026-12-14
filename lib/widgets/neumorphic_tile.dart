import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';

/// Soft raised rounded-square tile with its value displayed inside the box
/// and its label underneath.
class NeumorphicTile extends StatelessWidget {
  const NeumorphicTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.allowMultilineValue = false,
    this.emphasize = false,
    this.subdued = false,
    this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool allowMultilineValue;
  final bool emphasize;
  final bool subdued;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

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
            height: 82,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        Colors.white.withAlpha(22),
                        Colors.white.withAlpha(9),
                      ]
                    : [
                        Colors.white.withAlpha(218),
                        Colors.white.withAlpha(155),
                      ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected
                    ? scheme.primary
                    : (isDark
                        ? Colors.white.withAlpha(34)
                        : Colors.white.withAlpha(235)),
                width: selected ? 1.8 : 1.05,
              ),
              boxShadow: isDark
                  ? [
                      BoxShadow(
                        color: Colors.black.withAlpha(115),
                        blurRadius: 20,
                        spreadRadius: 0.5,
                        offset: const Offset(0, 9),
                      ),
                      BoxShadow(
                        color: selected
                            ? scheme.primary.withAlpha(85)
                            : AppColors.sageAqua.withAlpha(22),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.white.withAlpha(200),
                        blurRadius: 12,
                        offset: const Offset(-4, -4),
                      ),
                      BoxShadow(
                        color: selected
                            ? scheme.primary.withAlpha(75)
                            : AppColors.midnightTop.withAlpha(38),
                        blurRadius: 20,
                        spreadRadius: 0.5,
                        offset: const Offset(5, 9),
                      ),
                    ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        iconColor.withAlpha(42),
                        iconColor.withAlpha(18),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: iconColor.withAlpha(40),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: iconColor, size: 16),
                ),
                const SizedBox(height: 6),
                if (allowMultilineValue)
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                      color: scheme.onSurface,
                    ),
                  )
                else
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      subtitle,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: emphasize ? 16 : (subdued ? 13.5 : 14.5),
                        fontWeight: emphasize
                            ? FontWeight.w900
                            : (subdued ? FontWeight.w500 : FontWeight.w800),
                        color: subdued
                            ? scheme.onSurface.withAlpha(185)
                            : scheme.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              height: 1.2,
              color: scheme.onSurface.withAlpha(210),
            ),
          ),
        ],
      ),
    );
  }
}
