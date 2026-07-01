import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppThemes {
  // Theme Color Palettes
  static const Color darkBg = Color(0xFF0D0A1C);
  static const Color darkSurface = Color(0xFF17132B);
  static const Color darkCard = Color(0xFF201B3D);
  static const Color darkPrimary = Color(0xFF9F7AEA);
  static const Color darkSecondary = Color(0xFFF472B6);
  static const Color darkAccent = Color(0xFF60A5FA);
  
  static const Color lightBg = Color(0xFFF8F9FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFEDF2F7);
  static const Color lightPrimary = Color(0xFF6B46C1);
  static const Color lightSecondary = Color(0xFFD53F8C);
  static const Color lightAccent = Color(0xFF3182CE);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBg,
      colorScheme: const ColorScheme.dark(
        primary: darkPrimary,
        secondary: darkSecondary,
        tertiary: darkAccent,
        surface: darkSurface,
      ),
      cardColor: darkCard,
      textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme).copyWith(
        titleLarge: TextStyle(fontWeight: FontWeight.bold, color: Colors.white.withValues(alpha: 0.9)),
        bodyLarge: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
        bodyMedium: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: darkSurface,
        selectedItemColor: darkPrimary,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        elevation: 10,
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBg,
      colorScheme: const ColorScheme.light(
        primary: lightPrimary,
        secondary: lightSecondary,
        tertiary: lightAccent,
        surface: lightSurface,
      ),
      cardColor: lightCard,
      textTheme: GoogleFonts.outfitTextTheme(ThemeData.light().textTheme).copyWith(
        titleLarge: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
        bodyLarge: const TextStyle(color: Color(0xDE000000)),
        bodyMedium: const TextStyle(color: Colors.black54),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: lightSurface,
        selectedItemColor: lightPrimary,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        elevation: 10,
      ),
    );
  }
}
