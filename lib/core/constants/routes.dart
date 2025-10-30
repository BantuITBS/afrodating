// lib/core/constants/routes.dart

/// Central route constants for the AfroDating app.
/// Use these instead of hard-coded strings.
class AppRoutes {
  // Home
  static const String home = '/';

  // Interaction / Matching
  static const String interaction = '/interaction';

  // Profile
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';

  // Auth
  static const String login = '/auth/login';
  static const String signup = '/auth/signup';
  static const String forgotPassword = '/auth/forgot-password';

  // Premium / Payments
  static const String premium = '/premium';
  static const String paymentSuccess = '/payment/success';
  static const String paymentFailed = '/payment/failed';

  // Chat & Messaging
  static const String chat = '/chat';
  static const String chatDetail = '/chat/detail';

  // Settings
  static const String settings = '/settings';
  static const String notifications = '/settings/notifications';
  static const String privacy = '/settings/privacy';

  // Onboarding
  static const String onboarding = '/onboarding';

  // Legal
  static const String terms = '/legal/terms';
  static const String privacyPolicy = '/legal/privacy';
}