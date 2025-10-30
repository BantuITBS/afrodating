// lib/providers/auth_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthState {
  final String? userId;
  final String? token;
  final bool isLoggedIn;

  AuthState({
    this.userId,
    this.token,
    this.isLoggedIn = false,
  });

  AuthState copyWith({
    String? userId,
    String? token,
    bool? isLoggedIn,
  }) {
    return AuthState(
      userId: userId ?? this.userId,
      token: token ?? this.token,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState());

  void login(String userId, String token) {
    state = AuthState(
      userId: userId,
      token: token,
      isLoggedIn: true,
    );
  }

  void logout() {
    state = AuthState();
  }

  void updateToken(String token) {
    state = state.copyWith(token: token);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});