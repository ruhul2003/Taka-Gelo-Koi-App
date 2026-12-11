import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class MinimalCard extends StatelessWidget {
  const MinimalCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 22,
    this.onTap,
    this.backgroundColor,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = borderColor ??
        (isDark
            ? Colors.white.withAlpha(32)
            : Colors.white.withAlpha(235));

    final paddedChild = Padding(padding: padding, child: child);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: backgroundColor != null
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        Colors.white.withAlpha(20),
                        Colors.white.withAlpha(8),
                      ]
                    : [
                        Colors.white.withAlpha(212),
                        Colors.white.withAlpha(148),
                      ],
              ),
        color: backgroundColor,
        border: Border.all(color: border, width: 1.05),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(65),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.white.withAlpha(175),
                  blurRadius: 12,
                  offset: const Offset(-4, -4),
                ),
                BoxShadow(
                  color: AppColors.midnightTop.withAlpha(22),
                  blurRadius: 18,
                  offset: const Offset(4, 8),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? paddedChild
            : InkWell(
                onTap: onTap,
                child: paddedChild,
              ),
      ),
    );
  }
}
