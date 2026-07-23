import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_mentor_app/data/repositories/auth_repository.dart';
import 'package:kingdom_mentor_app/state/auth/auth_state.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

/// Riverpod StateNotifier managing authentication session and user role state.
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._authRepository) : super(const AuthInitial()) {
    _init();
  }

  final AuthRepository _authRepository;
  StreamSubscription<supabase.AuthState>? _subscription;

  void _init() {
    final session = _authRepository.currentSession;
    if (session != null) {
      _setAuthenticatedUser(session.user);
    } else {
      state = const Unauthenticated();
    }

    _subscription = _authRepository.authStateChanges.listen((data) {
      final event = data.event;
      final session = data.session;

      if (event == supabase.AuthChangeEvent.signedIn ||
          event == supabase.AuthChangeEvent.userUpdated ||
          event == supabase.AuthChangeEvent.tokenRefreshed) {
        if (session != null) {
          _setAuthenticatedUser(session.user);
        }
      } else if (event == supabase.AuthChangeEvent.signedOut) {
        state = const Unauthenticated();
      }
    });
  }

  void _setAuthenticatedUser(supabase.User user) {
    final isVerified = user.emailConfirmedAt != null;
    final role = (user.userMetadata?['role_primary'] as String?) ?? 'student';

    state = Authenticated(
      user: user,
      role: role,
      isEmailVerified: isVerified,
    );
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = const AuthLoading();
    try {
      final response = await _authRepository.signIn(
        email: email,
        password: password,
      );
      if (response.user != null) {
        _setAuthenticatedUser(response.user!);
      } else {
        state = const AuthError('Failed to sign in. Please try again.');
      }
    } on supabase.AuthException catch (e) {
      state = AuthError(_mapAuthErrorMessage(e.message));
    } on Exception {
      state = const AuthError('Connection error. Please check your internet.');
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
    required String role,
  }) async {
    state = const AuthLoading();
    try {
      final response = await _authRepository.signUp(
        email: email,
        password: password,
        displayName: displayName,
        role: role,
      );
      if (response.user != null) {
        _setAuthenticatedUser(response.user!);
      } else {
        state = const AuthError('Failed to create account.');
      }
    } on supabase.AuthException catch (e) {
      state = AuthError(_mapAuthErrorMessage(e.message));
    } on Exception {
      state = const AuthError('Connection error. Please check your internet.');
    }
  }

  Future<void> signOut() async {
    state = const AuthLoading();
    try {
      await _authRepository.signOut();
      state = const Unauthenticated();
    } on Exception {
      state = const Unauthenticated();
    }
  }

  Future<void> resendVerificationEmail(String email) async {
    try {
      await _authRepository.resendVerificationEmail(email);
    } on supabase.AuthException catch (e) {
      state = AuthError(_mapAuthErrorMessage(e.message));
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _authRepository.resetPassword(email);
    } on supabase.AuthException catch (e) {
      state = AuthError(_mapAuthErrorMessage(e.message));
    }
  }

  String _mapAuthErrorMessage(String error) {
    final lower = error.toLowerCase();
    if (lower.contains('invalid login credentials') ||
        lower.contains('invalid credentials')) {
      return 'Email or password is incorrect.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Please verify your email address before logging in.';
    }
    if (lower.contains('user already registered') ||
        lower.contains('email already exists')) {
      return 'An account with this email address already exists.';
    }
    if (lower.contains('password should be at least')) {
      return 'Password must be at least 8 characters long.';
    }
    return error;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
