import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Dark Mode Colors
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkText = Color(0xFFF1F5F9);
  static const Color darkPrimary = Color(0xFF3B82F6); // Blue 500 for accent

  // Light Mode Colors (Complementary Slate Palette)
  static const Color lightBackground = Color(0xFFF8FAFC); // Slate 50
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF0F172A); // Slate 900
  static const Color lightPrimary = Color(0xFF2563EB); // Blue 600

  // Gradients
  static const LinearGradient darkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0F172A), // Dark Slate
      Color(0xFF1E293B), // Slightly lighter Slate
      Color(0xFF020617), // Almost black
    ],
  );

  static const LinearGradient lightGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [lightBackground, lightBackground],
  );

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        surface: lightBackground,
        primary: lightPrimary,
        onSurface: lightText,
        onPrimary: Colors.white,
      ),
      scaffoldBackgroundColor:
          Colors.transparent, // Transparent to show gradient
      cardTheme: const CardThemeData(
        color: lightSurface,
        elevation: 1,
        margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      ),
      textTheme: GoogleFonts.interTextTheme(
        ThemeData.light().textTheme,
      ).apply(bodyColor: lightText, displayColor: lightText),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent, // Transparent app bar
        foregroundColor: lightText,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }

  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        surface: darkBackground,
        primary: darkPrimary,
        onSurface: darkText,
        onPrimary: Colors.white,
      ),
      scaffoldBackgroundColor:
          Colors.transparent, // Transparent to show gradient
      cardTheme: const CardThemeData(
        color: darkSurface,
        elevation: 0,
        margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      ),
      textTheme: GoogleFonts.interTextTheme(
        ThemeData.dark().textTheme,
      ).apply(bodyColor: darkText, displayColor: darkText),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: darkText,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }
}
