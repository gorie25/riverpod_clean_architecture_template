import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // ── Colors ──────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryLight = Color(0xFF9D97FF);
  static const Color primaryDark = Color(0xFF3D35CC);
  static const Color accent = Color(0xFFFF6584);
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFEF5350);

  static const Color white = Color(0xFFFFFFFF);
  static const Color scaffoldBg = Color(0xFFF5F4FF);
  static const Color surfaceColor = Color(0xFFFFFFFF);
  static const Color borderColor = Color(0xFFE0DFFF);

  static const Color blackDark = Color(0xFF1A1A2E);
  static const Color greyText = Color(0xFF757575);
  static const Color greyLight = Color(0xFFEEEEEE);

  // ── Text Styles ──────────────────────────────────────────────────────────
  static const TextStyle blackDark_24w700 = TextStyle(
    color: blackDark,
    fontSize: 24,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle blackDark_18w600 = TextStyle(
    color: blackDark,
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle blackDark_16w600 = TextStyle(
    color: blackDark,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle blackDark_14w500 = TextStyle(
    color: blackDark,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle blackDark_14w400 = TextStyle(
    color: blackDark,
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle grey_12w400 = TextStyle(
    color: greyText,
    fontSize: 12,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle white_16w600 = TextStyle(
    color: white,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  // ── Theme Data ──────────────────────────────────────────────────────────
  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: scaffoldBg,
        appBarTheme: const AppBarTheme(
          backgroundColor: white,
          foregroundColor: blackDark,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: blackDark_18w600,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: white,
            textStyle: white_16w600,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: primary,
          foregroundColor: white,
        ),
        cardTheme: CardThemeData(
          color: surfaceColor,
          elevation: 2,
          shadowColor: primary.withValues(alpha: 0.15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: borderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primary, width: 2),
          ),
        ),
      );
}
