import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Core Ocean-Teal Fintech Palette (disciplined, vibrant, high-contrast)
  static const Color blushPink = Color(0xFFFB7185);
  static const Color warmTaupe = Color(0xFFCBD8E6);
  static const Color iceWhite = Color(0xFFF4F7FA);
  static const Color paleMist = Color(0xFFDCE5EE);
  static const Color sageAqua = Color(0xFF2DD4BF);
  static const Color slateTeal = Color(0xFF0D9488);

  // Header & Dark Panel Tones (Deep Ocean Navy-Teal)
  static const Color midnightTop = Color(0xFF0B253C);
  static const Color midnightBottom = Color(0xFF144862);
  static const Color midnightCard = Color(0xFF10344A);
  static const Color midnightField = Color(0xFF184863);
  static const Color indigo = slateTeal;
  static const Color indigoGlow = slateTeal;
  static const Color indigoLight = sageAqua;

  // Light Sheet & Soft Neumorphic Surfaces
  static const Color lavenderSheet = iceWhite;
  static const Color lavenderTile = Color(0xFFFFFFFF);
  static const Color lavenderShadowDark = warmTaupe;
  static const Color lavenderShadowLight = Color(0xFFFFFFFF);

  // Semantic colors
  static const Color income = Color(0xFF059669);
  static const Color incomeOnDark = Color(0xFF34D399);
  static const Color expense = Color(0xFFE11D48);
  static const Color expenseOnDark = blushPink;
  static const Color warning = Color(0xFFD97706);

  // Dark palette
  static const Color darkBg = Color(0xFF0A1622);
  static const Color darkSurface = Color(0xFF122334);
  static const Color darkSurfaceElevated = Color(0xFF1A3147);
  static const Color darkBorder = Color(0xFF25425E);
  static const Color darkText = Color(0xFFF4F8FB);
  static const Color darkTextMuted = Color(0xFF94B0C7);

  // Light palette
  static const Color lightBg = iceWhite;
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFE7EFF6);
  static const Color lightBorder = paleMist;
  static const Color lightText = Color(0xFF0F2233);
  static const Color lightTextMuted = Color(0xFF546E82);

  // Full-app Glassmorphism Backdrop Colors
  static const Color lightGlassStart = Color(0xFFD8EEF3);
  static const Color lightGlassMid = Color(0xFFECF6F8);
  static const Color lightGlassEnd = Color(0xFFCDE9E8);
  static const Color darkGlassStart = Color(0xFF050F1A);
  static const Color darkGlassMid = Color(0xFF0B253C);
  static const Color darkGlassEnd = Color(0xFF124156);

  /// Adaptive Ocean-Teal gradient for hero headers in light & dark mode.
  static List<Color> heroGradient(bool isDark) => isDark
      ? const [darkSurface, midnightTop]
      : const [midnightTop, midnightBottom];
}

class AppTheme {
  AppTheme._();

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: AppColors.sageAqua,
      onPrimary: AppColors.darkBg,
      secondary: AppColors.sageAqua,
      onSecondary: AppColors.darkBg,
      error: AppColors.blushPink,
      onError: AppColors.darkBg,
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
      primary: AppColors.slateTeal,
      onPrimary: AppColors.iceWhite,
      secondary: AppColors.income,
      onSecondary: AppColors.iceWhite,
      error: AppColors.expense,
      onError: AppColors.iceWhite,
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
          borderSide: BorderSide(color: scheme.error),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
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
