// lib/core/constants/colors.dart
import 'package:flutter/material.dart';

class AppColors {
  // Primary: Vibrant Coral Pink
  static const Color primary = Color(0xFFE52D71); // #E52D71

  // Secondary: Soft Purple
  static const Color secondary = Color(0xFFB3125D); // #B3125D

  // Add to your AppColors class in colors.dart
  static const Color accentRed = Color(0xFFFF4757); // Or any red color you prefer

  // Backgrounds
  static const Color backgroundBlack = Color(0xFF1A1A2E); // Dark blue-black
  static const Color backgroundDark = Color(0xFF2C003E);   // Deep purple

  // Text
  static const Color textWhite = Colors.white;
  static const Color textLight = Color(0xFFE0E0E0);

  // Neutral
  static const Color neutralGrey = Color(0xFF9E9E9E);
  static const Color divider = Color(0xFF424242);

  // Premium
  static const Color gold = Color(0xFFFFD700);
  static const Color platinum = Color(0xFFE5E4E2);

  // Status
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFF44336);

  // Gradients for different membership levels
  static const Gradient premiumGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, secondary],
  );

  static const Gradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFD700), Color(0xFFFFA000)], // Gold to darker gold
  );

  static const Gradient platinumGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE5E4E2), Color(0xFFB8B8B8)], // Platinum to gray
  );
}