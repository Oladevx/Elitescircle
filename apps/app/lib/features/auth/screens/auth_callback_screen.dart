import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:elites_circle_app/state/auth/auth_providers.dart';
import 'package:elites_circle_app/state/auth/auth_state.dart';

/// OAuth callback catch-all screen.
///
/// After a Google OAuth redirect the browser returns to the app. The
/// Supabase client automatically exchanges the tokens from the URL fragment
/// during initialization (before GoRouter evaluates). This screen exists
/// purely so GoRouter has a valid route to land on during the brief window
/// before the auth state resolves and the redirect guard sends the user
/// to the correct dashboard.
class AuthCallbackScreen extends ConsumerWidget {
  const AuthCallbackScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateNotifierProvider);

    // If the session was already recovered, navigate immediately.
    if (auth is Authenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/');
      });
    }

    // If an error occurred during the exchange, offer a way out.
    if (auth is AuthError) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text('Sign-in did not complete',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(auth.message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => context.go('/landing'),
                  child: const Text('Go to Home'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Default: show a spinner while the session recovers.
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Completing sign-in\u2026'),
          ],
        ),
      ),
    );
  }
}
