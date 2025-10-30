// lib/providers/theme_provider.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_theme.dart';

final themeProvider = ChangeNotifierProvider<ThemeProvider>((ref) {
  return ThemeProvider();
});

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = true;

  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void setDarkMode(bool isDark) {
    _isDarkMode = isDark;
    notifyListeners();
  }

  ThemeData get currentTheme {
    return _isDarkMode ? AppTheme.dark : AppTheme.light;
  }

  // PRESERVED: Getter for profile card gradient
  Gradient get profileCardGradient {
    return const LinearGradient(
      colors: [AppTheme.profileCardStart, AppTheme.profileCardEnd],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  // PRESERVED: Getter for text colors based on theme
  Color get textColor {
    return _isDarkMode ? Colors.white : AppTheme.light.textTheme.bodyLarge!.color!;
  }

  // PRESERVED: Getter for icon colors based on theme
  Color get iconColor {
    return _isDarkMode ? Colors.white : AppTheme.light.iconTheme.color!;
  }
}