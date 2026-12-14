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
                  color: Colors.black.withAlpha(115),
                  blurRadius: 24,
                  spreadRadius: 1,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: AppColors.sageAqua.withAlpha(24),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.white.withAlpha(195),
                  blurRadius: 14,
                  offset: const Offset(-5, -5),
                ),
                BoxShadow(
                  color: AppColors.midnightTop.withAlpha(36),
                  blurRadius: 24,
                  spreadRadius: 1,
                  offset: const Offset(5, 10),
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
