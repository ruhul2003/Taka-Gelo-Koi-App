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
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = backgroundColor ?? scheme.surface;
    final border = borderColor ??
        (isDark ? scheme.outline : Colors.white.withAlpha(220));

    final paddedChild = Padding(padding: padding, child: child);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(115),
                  blurRadius: 22,
                  spreadRadius: 1,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: AppColors.indigoGlow.withAlpha(24),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ]
            : [
                const BoxShadow(
                  color: AppColors.lavenderShadowLight,
                  blurRadius: 14,
                  offset: Offset(-5, -5),
                ),
                BoxShadow(
                  color: AppColors.lavenderShadowDark.withAlpha(205),
                  blurRadius: 22,
                  spreadRadius: 1,
                  offset: const Offset(6, 10),
                ),
                BoxShadow(
                  color: AppColors.indigoGlow.withAlpha(18),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: BorderSide(color: border, width: 1),
        ),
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
