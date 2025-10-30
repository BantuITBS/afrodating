// lib/core/constants/app_theme.dart
import 'package:flutter/material.dart';

class AppTheme {
  // Light theme with faint purple colors - PRESERVING existing beautiful colors
  static final ThemeData light = ThemeData(
    brightness: Brightness.light,
    primarySwatch: Colors.purple,
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    // ADDED: Integrated theme provider colors while preserving existing scheme
    colorScheme: const ColorScheme.light(
      primary: Color(0xFFF3E5F5), // Very light purple from theme provider
      secondary: Color(0xFFE1BEE7), // Light purple from theme provider
      background: Color(0xFFFAF8FC), // Off-white with purple tint
      surface: Colors.white,
      onPrimary: Color(0xFF4A4458), // Dark purple-gray for text
      onSecondary: Color(0xFF4A4458),
      onBackground: Color(0xFF4A4458),
      onSurface: Color(0xFF4A4458),
    ),
    cardColor: Colors.white,
    dialogBackgroundColor: Colors.white,
    iconTheme: const IconThemeData(color: Color(0xFF7B1FA2)), // Purple icons
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Color(0xFF4A4458)),
      bodyMedium: TextStyle(color: Color(0xFF4A4458)),
      titleLarge: TextStyle(color: Color(0xFF4A4458)),
      titleMedium: TextStyle(color: Color(0xFF4A4458)),
      titleSmall: TextStyle(color: Color(0xFF4A4458)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: const Color(0xFFE1BEE7).withOpacity(0.3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: const Color(0xFFE1BEE7).withOpacity(0.3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFCE93D8)),
      ),
    ),
  );

  // Dark theme - PRESERVING existing beautiful gradient colors
  static final ThemeData dark = ThemeData(
    brightness: Brightness.dark,
    primarySwatch: Colors.purple,
    scaffoldBackgroundColor: const Color(0xFF1A1A2E),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    // ADDED: Integrated theme provider colors while preserving existing scheme
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF2C003E), // Dark purple from theme provider
      secondary: Color(0xFFE52D71), // Pink accent from theme provider
      background: Color(0xFF1A0026), // Dark background from theme provider
      surface: Color(0xFF2D1B3D),
    ),
    cardColor: const Color(0xFF2D1B3D),
    dialogBackgroundColor: const Color(0xFF2D1B3D),
  );

  // PRESERVED: Original beautiful gradient colors for profile cards
  static const Color profileCardStart = Color(0xFF8A6DA8);
  static const Color profileCardEnd = Color(0xFF4A2C5F);
  static const Color accentLavender = Color(0xFFD4B3E6);
  
  // PRESERVED: Beautiful reaction button colors
  static const Color likeBlue = Color(0xFFA8C6FA);
  static const Color lovePink = Color(0xFFE68BB8);
  static const Color hotOrange = Color(0xFFFFB74D);
  static const Color chatGreen = Color(0xFF81C784);
  static const Color videoPurple = Color(0xFFBA68C8);
}