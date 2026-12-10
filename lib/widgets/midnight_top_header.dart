import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'taka_logo.dart';

/// Top header with logo on the top-left, brand title, and language/theme/menu on the right.
class MidnightTopHeader extends StatelessWidget {
  const MidnightTopHeader({
    super.key,
    required this.isBengali,
    required this.isDarkTheme,
    required this.onDarkBackground,
    required this.onToggleLanguage,
    required this.onToggleTheme,
    this.onOpenDrawer,
  });

  final bool isBengali;
  final bool isDarkTheme;
  final bool onDarkBackground;
  final VoidCallback onToggleLanguage;
  final VoidCallback onToggleTheme;
  final VoidCallback? onOpenDrawer;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fgColor = onDarkBackground ? Colors.white : scheme.onSurface;
    final pillBg = onDarkBackground
        ? Colors.white.withAlpha(18)
        : (isDarkTheme
            ? AppColors.darkSurfaceElevated
            : Colors.white.withAlpha(220));

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 12, 10),
      child: Row(
        children: [
          const TakaWalletLogo(size: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Taka Gelo Koi',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: fgColor,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  'টাকা গেল কই',
                  style: TextStyle(
                    color: fgColor.withAlpha(155),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          TextButton(
            onPressed: onToggleLanguage,
            style: TextButton.styleFrom(
              minimumSize: const Size(42, 36),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              backgroundColor: pillBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
            child: Text(
              isBengali ? 'EN' : 'বাং',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: onDarkBackground ? Colors.white : AppColors.indigoGlow,
              ),
            ),
          ),
          IconButton(
            onPressed: onToggleTheme,
            icon: Icon(
              isDarkTheme ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              size: 22,
              color: fgColor,
            ),
          ),
          if (onOpenDrawer != null)
            IconButton(
              onPressed: onOpenDrawer,
              icon: Icon(
                Icons.menu_rounded,
                size: 24,
                color: fgColor,
              ),
            ),
        ],
      ),
    );
  }
}
