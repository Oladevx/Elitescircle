import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_mentor_app/core/router/route_names.dart';
import 'package:kingdom_mentor_app/features/auth/screens/forgot_password_screen.dart';
import 'package:kingdom_mentor_app/features/auth/screens/login_screen.dart';
import 'package:kingdom_mentor_app/features/auth/screens/signup_screen.dart';
import 'package:kingdom_mentor_app/features/auth/screens/splash_screen.dart';
import 'package:kingdom_mentor_app/features/auth/screens/verify_email_screen.dart';
import 'package:kingdom_mentor_app/features/dev/screens/style_guide_screen.dart';
import 'package:kingdom_mentor_app/state/auth/auth_providers.dart';
import 'package:kingdom_mentor_app/state/auth/auth_state.dart';

/// App router provider — watches auth state and redirects accordingly.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: RouteNames.splash,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: _RiverpodRefreshListenable(ref),
    redirect: (context, state) {
      final auth = ref.read(authStateNotifierProvider);
      final loc = state.matchedLocation;

      final isAuthRoute = loc == RouteNames.login ||
          loc == RouteNames.signup ||
          loc == RouteNames.forgotPassword;

      if (auth is AuthInitial || auth is AuthLoading) {
        return loc == RouteNames.splash ? null : RouteNames.splash;
      }

      if (auth is Unauthenticated || auth is AuthError) {
        if (isAuthRoute || loc == RouteNames.devStyleGuide) return null;
        return RouteNames.login;
      }

      if (auth is Authenticated) {
        if (!auth.isEmailVerified) {
          return loc == RouteNames.verifyEmail ? null : RouteNames.verifyEmail;
        }

        if (loc == RouteNames.verifyEmail || isAuthRoute || loc == RouteNames.splash) {
          switch (auth.role) {
            case 'mentor':
              return RouteNames.mentorDashboard;
            case 'admin':
              return RouteNames.adminDashboard;
            case 'student':
            default:
              return RouteNames.studentHome;
          }
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: RouteNames.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteNames.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.signup,
        name: 'signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: RouteNames.verifyEmail,
        name: 'verify-email',
        builder: (context, state) => const VerifyEmailScreen(),
      ),
      GoRoute(
        path: RouteNames.forgotPassword,
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      if (kDebugMode)
        GoRoute(
          path: RouteNames.devStyleGuide,
          name: 'dev-style-guide',
          builder: (context, state) => const StyleGuideScreen(),
        ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Route not found: ${state.uri}')),
    ),
  );
});

class _RiverpodRefreshListenable extends ChangeNotifier {
  _RiverpodRefreshListenable(this._ref) {
    _subscription = _ref.listen<AuthState>(
      authStateNotifierProvider,
      (previous, next) => notifyListeners(),
    );
  }

  final Ref _ref;
  late final ProviderSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.close();
    super.dispose();
  }
}
