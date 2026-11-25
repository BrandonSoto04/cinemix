import 'package:flutter/material.dart';

class AppTheme {
  static const Color bgLightBlue = Color(0xFFEEF3FB);
  static const Color surfaceWhite = Colors.white;
  static const Color navyPrimary = Color(0xFF132247);
  static const Color borderDark = Color(0xFF0E172A);
  static const Color accentBlue = Color(0xFF1E78D6);
  static const Color textSlate = Color(0xFF334155);

  ThemeData getTheme() {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: navyPrimary,
      brightness: Brightness.light,
    );

    final colorScheme = baseScheme.copyWith(
      primary: navyPrimary,
      onPrimary: Colors.white,
      secondary: accentBlue,
      onSecondary: Colors.white,
      surface: bgLightBlue,
      onSurface: borderDark,
      surfaceContainerLowest: surfaceWhite,
      surfaceContainerLow: const Color(0xFFF6F9FE),
      surfaceContainer: const Color(0xFFE3ECFA),
      surfaceContainerHigh: const Color(0xFFD7E4F8),
      outline: borderDark,
      outlineVariant: const Color(0xFFCBD5E1),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bgLightBlue,
      canvasColor: bgLightBlue,
      appBarTheme: const AppBarTheme(
        backgroundColor: bgLightBlue,
        foregroundColor: borderDark,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: borderDark, size: 24),
        titleTextStyle: TextStyle(
          color: borderDark,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        shadowColor: navyPrimary.withValues(alpha: 0.12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFD5E1F5), width: 1.2),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceWhite,
        selectedColor: navyPrimary,
        labelStyle: const TextStyle(
          color: borderDark,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
        side: const BorderSide(color: borderDark, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: navyPrimary,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: navyPrimary,
          backgroundColor: surfaceWhite,
          side: const BorderSide(color: borderDark, width: 1.8),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceWhite,
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderDark, width: 2.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: accentBlue, width: 2.3),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFD5E1F5),
        thickness: 1.2,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(color: borderDark, fontWeight: FontWeight.w900),
        headlineMedium: TextStyle(color: borderDark, fontWeight: FontWeight.w800),
        headlineSmall: TextStyle(color: borderDark, fontWeight: FontWeight.w800),
        titleLarge: TextStyle(color: borderDark, fontWeight: FontWeight.w800),
        titleMedium: TextStyle(color: borderDark, fontWeight: FontWeight.w700),
        titleSmall: TextStyle(color: textSlate, fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(color: borderDark),
        bodyMedium: TextStyle(color: textSlate),
        bodySmall: TextStyle(color: textSlate),
      ),
    );
  }
}