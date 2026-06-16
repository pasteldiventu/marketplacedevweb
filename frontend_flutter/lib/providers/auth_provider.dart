import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';

class AuthState {
  final UserModel? user;
  final String? token;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.user,
    this.token,
    this.isLoading = false,
    this.error,
  });

  bool get isAuthenticated => token != null && user != null;

  AuthState copyWith({
    UserModel? user,
    String? token,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) =>
      AuthState(
        user: user ?? this.user,
        token: token ?? this.token,
        isLoading: isLoading ?? this.isLoading,
        error: clearError ? null : (error ?? this.error),
      );
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref _ref;

  AuthNotifier(this._ref) : super(const AuthState()) {
    _init();
  }

  Future<void> _init() async {
    final authService = _ref.read(authServiceProvider);
    final session = await authService.loadSession();
    if (session != null) {
      _ref.read(dioProvider).options.headers['Authorization'] =
          'Bearer ${session.token}';
      state = AuthState(user: session.user, token: session.token);
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final authService = _ref.read(authServiceProvider);
      final response = await authService.login(email, password);
      await authService.saveSession(response.accessToken, response.user);
      _ref.read(dioProvider).options.headers['Authorization'] =
          'Bearer ${response.accessToken}';
      state = AuthState(user: response.user, token: response.accessToken, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceFirst('ApiException: ', ''),
      );
      return false;
    }
  }

  Future<void> logout() async {
    await _ref.read(authServiceProvider).clearSession();
    _ref.read(dioProvider).options.headers.remove('Authorization');
    state = const AuthState();
  }
}
