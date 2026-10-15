import 'package:flutter/foundation.dart';
import 'package:elites_circle_app/core/config/app_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Data repository wrapping Supabase Auth operations.
class AuthRepository {
  AuthRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// Production URL used for OAuth redirects and email confirmation links.
  /// Must match the "Site URL" in Supabase Dashboard → Auth → URL Configuration.
  /// Env-aware via [AppConfig.siteUrl] (`--dart-define=SITE_URL=...`).
  static String get _siteUrl => AppConfig.siteUrl;

  User? get currentUser => _client.auth.currentUser;
  Session? get currentSession => _client.auth.currentSession;
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// Sign up with email & password
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String displayName,
    required String role,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {
        'display_name': displayName,
        'role_primary': role,
      },
      emailRedirectTo: '$_siteUrl/#/verify-email',
    );
    return response;
  }

  /// Sign in with email & password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return response;
  }

  /// Sign out
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Send password reset link to email.
  /// The link in the email will redirect back to the production site.
  Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(
      email,
      redirectTo: '$_siteUrl/#/verify-email',
    );
  }

  /// Resend email verification.
  /// The link in the email will redirect back to the production site.
  Future<void> resendVerificationEmail(String email) async {
    await _client.auth.resend(
      type: OtpType.signup,
      email: email,
      emailRedirectTo: '$_siteUrl/#/verify-email',
    );
  }

  /// Sign in with Google OAuth.
  ///
  /// The [redirectTo] must be the **root** of the production site — not a
  /// hash route like `/#/auth/callback`. With Flutter's default hash-based
  /// URL strategy, Supabase replaces everything after `#` with the OAuth
  /// token fragment, so any hash route path would be lost. The Supabase
  /// client automatically detects and exchanges the tokens from the URL
  /// during initialization, so we only need the root URL here.
  Future<bool> signInWithGoogle() async {
    return await _client.auth.signInWithOAuth(
      OAuthProvider.google,
      // Single redirect: mobile deep-link; web uses Supabase siteUrl.
      redirectTo: kIsWeb ? null : 'io.supabase.elitescircle://login-callback',
    );
  }
}
