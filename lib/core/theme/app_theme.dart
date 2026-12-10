import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Signature Midnight Indigo & Violet Glow (from reference upper/lower dark panels)
  static const Color midnightTop = Color(0xFF141932);
  static const Color midnightBottom = Color(0xFF1E2547);
  static const Color midnightCard = Color(0xFF1A203D);
  static const Color midnightField = Color(0xFF232B4E);
  static const Color indigo = Color(0xFF4F46E5);
  static const Color indigoGlow = Color(0xFF6373FF);
  static const Color indigoLight = Color(0xFF7B88FF);

  // Signature Lavender-Ice Neumorphic Surface (from reference lower/upper light sheets)
  static const Color lavenderSheet = Color(0xFFEDF0FA);
  static const Color lavenderTile = Color(0xFFF6F8FE);
  static const Color lavenderShadowDark = Color(0xFFD0D7EC);
  static const Color lavenderShadowLight = Color(0xFFFFFFFF);

  // Semantic colors
  static const Color income = Color(0xFF10B981);
  static const Color expense = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);

  // Dark palette
  static const Color darkBg = Color(0xFF12162B);
  static const Color darkSurface = Color(0xFF1A203B);
  static const Color darkSurfaceElevated = Color(0xFF232A4A);
  static const Color darkBorder = Color(0xFF2D365E);
  static const Color darkText = Color(0xFFF8FAFC);
  static const Color darkTextMuted = Color(0xFF9AA5C4);

  // Light palette
  static const Color lightBg = lavenderSheet;
  static const Color lightSurface = lavenderTile;
  static const Color lightSurfaceElevated = Color(0xFFE3E8F6);
  static const Color lightBorder = Color(0xFFDCE2F3);
  static const Color lightText = Color(0xFF171D36);
  static const Color lightTextMuted = Color(0xFF6B7596);
}

class AppTheme {
  AppTheme._();

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: AppColors.indigoGlow,
      onPrimary: Colors.white,
      secondary: AppColors.income,
      onSecondary: Colors.white,
      error: AppColors.expense,
      onError: Colors.white,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkText,
      outline: AppColors.darkBorder,
      surfaceContainerHighest: AppColors.darkSurfaceElevated,
    );

    return _buildTheme(
      scheme: scheme,
      scaffoldBg: AppColors.darkBg,
      textPrimary: AppColors.darkText,
      textMuted: AppColors.darkTextMuted,
      borderColor: AppColors.darkBorder,
      inputFill: AppColors.darkSurfaceElevated,
    );
  }

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: AppColors.indigoGlow,
      onPrimary: Colors.white,
      secondary: AppColors.income,
      onSecondary: Colors.white,
      error: AppColors.expense,
      onError: Colors.white,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightText,
      outline: AppColors.lightBorder,
      surfaceContainerHighest: AppColors.lightSurfaceElevated,
    );

    return _buildTheme(
      scheme: scheme,
      scaffoldBg: AppColors.lightBg,
      textPrimary: AppColors.lightText,
      textMuted: AppColors.lightTextMuted,
      borderColor: AppColors.lightBorder,
      inputFill: AppColors.lightSurfaceElevated,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required Color scaffoldBg,
    required Color textPrimary,
    required Color textMuted,
    required Color borderColor,
    required Color inputFill,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: borderColor,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: TextStyle(color: textMuted, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.expense),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          side: BorderSide(color: borderColor),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
