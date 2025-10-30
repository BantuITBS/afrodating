// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/interaction/interaction_page.dart';
import 'screens/signup_page.dart';
import 'providers/theme_provider.dart';

void main() {
  runApp(const ProviderScope(child: AfroDatingApp()));
}

class AfroDatingApp extends ConsumerWidget {
  const AfroDatingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeNotifier = ref.watch(themeProvider);

    return MaterialApp(
      title: 'AfroDating',
      debugShowCheckedModeBanner: false,
      themeMode: themeNotifier.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: AppTheme.light, // Uses the integrated light theme
      darkTheme: AppTheme.dark, // Uses the integrated dark theme
      home: const HomeScreen(),
      routes: {
        '/interaction': (context) => const InteractionPage(),
        '/signup': (context) => const SignupPage(),
      },
    );
  }
}