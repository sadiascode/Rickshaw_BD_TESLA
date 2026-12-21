import 'package:flutter/material.dart';

class AppTheme {
  static const Color bdGreen = Color(0xFF006A4E);
  static const Color bdGreenDark = Color(0xFF004734);
  static const Color bdGreenLight = Color(0xFF0B8A66);
  static const Color bdRed = Color(0xFFF42A41);
  static const Color rickshawGold = Color(0xFFFFB800);
  static const Color rickshawOrange = Color(0xFFFF6D00);
  static const Color surfaceDark = Color(0xFF0D1B16);
  static const Color cardDark = Color(0xFF142821);
  static const Color creamWhite = Color(0xFFFFFBF2);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: bdGreenLight,
        secondary: rickshawGold,
        tertiary: bdRed,
        surface: surfaceDark,
        onPrimary: Colors.white,
        onSecondary: Colors.black,
        onSurface: creamWhite,
      ),
      scaffoldBackgroundColor: surfaceDark,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF09130F),
        foregroundColor: creamWhite,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: cardDark,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: rickshawGold.withValues(alpha: 0.2)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: bdGreen,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
