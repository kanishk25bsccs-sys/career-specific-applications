import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const primaryGreen = Color(0xFF167A4A);
  static const deepGreen = Color(0xFF123D2A);
  static const softGreen = Color(0xFFE7F4EA);

  static final light = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryGreen,
      brightness: Brightness.light,
    ).copyWith(
      primary: primaryGreen,
      onPrimary: Colors.white,
      primaryContainer: softGreen,
      onPrimaryContainer: deepGreen,
      surface: Colors.white,
      onSurface: deepGreen,
    ),
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xFFF5F9F5),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFF5F9F5),
      foregroundColor: deepGreen,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFD7E5DA)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFD7E5DA)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: primaryGreen, width: 2),
      ),
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
    ),
  );
}
