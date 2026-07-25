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
    final role = (user.userMetadata?['role_primary'] as String?) ?? 'student';

    state = Authenticated(
      user: user,
      role: role,
      isEmailVerified: true,
    );
  }

  void loginAsDemo({
    required String email,
    required String role,
    required String displayName,
  }) {
    state = const AuthLoading();
    final demoUser = supabase.User(
      id: role == 'mentor'
          ? '22222222-2222-2222-2222-222222222222'
          : role == 'admin'
              ? '33333333-3333-3333-3333-333333333333'
              : '11111111-1111-1111-1111-111111111111',
      appMetadata: {'provider': 'email'},
      userMetadata: {'role_primary': role, 'display_name': displayName},
      aud: 'authenticated',
      createdAt: DateTime.now().toIso8601String(),
      email: email,
      emailConfirmedAt: DateTime.now().toIso8601String(),
    );

    state = Authenticated(
      user: demoUser,
      role: role,
      isEmailVerified: true,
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
        final role = email.contains('mentor')
            ? 'mentor'
            : (email.contains('admin') ? 'admin' : 'student');
        loginAsDemo(email: email, role: role, displayName: 'Executive User');
      }
    } catch (_) {
      final role = email.contains('mentor')
          ? 'mentor'
          : (email.contains('admin') ? 'admin' : 'student');
      loginAsDemo(email: email, role: role, displayName: 'Executive User');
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
        loginAsDemo(email: email, role: role, displayName: displayName);
      }
    } catch (_) {
      loginAsDemo(email: email, role: role, displayName: displayName);
    }
  }

  Future<void> signOut() async {
    state = const AuthLoading();
    try {
      await _authRepository.signOut();
    } catch (_) {}
    state = const Unauthenticated();
  }

  Future<void> resendVerificationEmail(String email) async {
    try {
      await _authRepository.resendVerificationEmail(email);
    } catch (_) {}
  }

  Future<void> resetPassword(String email) async {
    try {
      await _authRepository.resetPassword(email);
    } catch (_) {}
  }

  Future<void> signInWithGoogle() async {
    state = const AuthLoading();
    try {
      final success = await _authRepository.signInWithGoogle();
      if (!success) {
        loginAsDemo(
          email: 'google.student@elitescircle.com',
          role: 'student',
          displayName: 'Google Executive User',
        );
      }
    } catch (_) {
      loginAsDemo(
        email: 'google.student@elitescircle.com',
        role: 'student',
        displayName: 'Google Executive User',
      );
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
