import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:elites_circle_app/data/repositories/auth_repository.dart';
import 'package:elites_circle_app/state/auth/auth_state.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

/// Repository for Supabase RPC calls that fetch profile data
/// (kept separate from auth tokens).
class _ProfileClient {
  final supabase.SupabaseClient _client;

  _ProfileClient(this._client);

  /// Fetch the active role from the profiles table via RPC.
  /// Falls back to the metadata value if the RPC fails (e.g. profile
  /// row doesn't exist yet, or the function hasn't been deployed).
  Future<String?> fetchActiveRole() async {
    try {
      final result = await _client.rpc<dynamic>('read_active_role');
      return result as String?;
    } catch (_) {
      return null;
    }
  }
}

/// Riverpod StateNotifier managing authentication session and user role state.
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._authRepository)
      : super(const AuthInitial()) {
    _profileClient = _ProfileClient(supabase.Supabase.instance.client);
    _init();
  }

  final AuthRepository _authRepository;
  late final _ProfileClient _profileClient;
  StreamSubscription<supabase.AuthState>? _subscription;

  void _init() {
    final session = _authRepository.currentSession;
    if (session != null) {
      unawaited(_setAuthenticatedUser(session.user));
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
          unawaited(_setAuthenticatedUser(session.user));
        }
      } else if (event == supabase.AuthChangeEvent.signedOut) {
        // Signed-out always wins — clear any in-flight role state.
        state = const Unauthenticated();
      }
    });
  }

  Future<void> _setAuthenticatedUser(supabase.User user) async {
    await _resolveRole(user);
  }

  Future<void> _resolveRole(supabase.User user) async {
    // Fail-closed: default to least-privileged role, never admin.
    var role = 'student';
    try {
      final metadataRole =
          (user.userMetadata?['role_primary'] as String?) ?? 'student';
      // Only accept known roles from metadata; anything else -> student.
      const allowed = {'student', 'mentor', 'admin'};
      final base = allowed.contains(metadataRole) ? metadataRole : 'student';
      final profileRole = await _profileClient.fetchActiveRole();
      final candidate = profileRole ?? base;
      role = allowed.contains(candidate) ? candidate : 'student';
    } catch (_) {
      role = 'student';
    }

    state = Authenticated(
      user: user,
      role: role,
      isEmailVerified: user.emailConfirmedAt != null,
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
        await _setAuthenticatedUser(response.user!);
      } else {
        state = const AuthError('Unable to sign in. Please check your credentials.');
      }
    } catch (error) {
      if (error is supabase.AuthException) {
        state = AuthError(error.message);
      } else {
        state = AuthError(error.toString());
      }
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
      final user = response.user;
      if (user != null && response.session != null) {
        await _setAuthenticatedUser(user);
      } else {
        // Email confirmation required (autoconfirm off): a fresh signup has
        // no session. An existing account returns the stored user instead of
        // an error, which would otherwise silently log in with its old role.
        final isFreshAccount = DateTime.now()
                .difference(DateTime.tryParse(user?.createdAt ?? '') ?? DateTime.now())
                .inMinutes <
            2;
        state = isFreshAccount
            ? AwaitingVerification(email)
            : const AuthError(
                'An account with this email already exists. Sign in instead.',
              );
      }
    } catch (error) {
      final errorStr = error.toString();
      if (errorStr.contains('rate limit')) {
        state = const AuthError(
          'Email confirmation limit reached for today. Please check your email inbox to confirm your account or sign in with your email and password.',
        );
      } else if (error is supabase.AuthException) {
        state = AuthError(error.message);
      } else {
        state = AuthError(errorStr);
      }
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
        state = const AuthError('Google Sign-In is unavailable. Please try again later.');
      }
    } catch (error) {
      state = AuthError(error.toString());
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
