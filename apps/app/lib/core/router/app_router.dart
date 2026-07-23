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
import 'package:kingdom_mentor_app/shared/layouts/admin_shell.dart';
import 'package:kingdom_mentor_app/shared/layouts/mentor_shell.dart';
import 'package:kingdom_mentor_app/shared/layouts/pending_verification_shell.dart';
import 'package:kingdom_mentor_app/shared/layouts/student_shell.dart';
import 'package:kingdom_mentor_app/shared/widgets/placeholder_feature_screen.dart';
import 'package:kingdom_mentor_app/state/auth/auth_providers.dart';
import 'package:kingdom_mentor_app/state/auth/auth_state.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

/// App router provider — complete route tree for all roles and modules.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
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
      // ── Auth Routes ───────────────────────────────────────────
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
      GoRoute(
        path: RouteNames.pending,
        name: 'pending',
        builder: (context, state) => const PendingVerificationShell(),
      ),

      // ── Student Shell Route Tree ──────────────────────────────
      ShellRoute(
        builder: (context, state, child) => StudentShell(child: child),
        routes: [
          GoRoute(
            path: RouteNames.studentHome,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Student Home Dashboard',
              loopReference: 'Loop 24 (Student Dashboard)',
              icon: Icons.home_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.studentMentors,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Mentor Directory',
              loopReference: 'Loop 8 (Public Mentor Directory)',
              icon: Icons.people_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.studentPrograms,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'My Programs & Courses',
              loopReference: 'Loop 12 (Enrollment & Programs)',
              icon: Icons.school_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.studentPrayerRoom,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Prayer Room',
              loopReference: 'Loop 27 (Prayer Room)',
              icon: Icons.volunteer_activism_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.studentBookings,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'My Consultations & Bookings',
              loopReference: 'Loop 28 (Booking & Availability)',
              icon: Icons.calendar_month_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.studentStore,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Digital Store',
              loopReference: 'Loop 31 (Digital Store)',
              icon: Icons.storefront_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.studentEvents,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Events & Tickets',
              loopReference: 'Loop 32 (Events & Ticketing)',
              icon: Icons.event_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.studentNotifications,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Notifications',
              loopReference: 'Loop 34 (Notifications Engine)',
              icon: Icons.notifications_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.studentProfile,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Student Profile',
              loopReference: 'Loop 7 (Student Profile)',
              icon: Icons.person_rounded,
            ),
          ),
        ],
      ),

      // ── Mentor Shell Route Tree ───────────────────────────────
      ShellRoute(
        builder: (context, state, child) => MentorShell(child: child),
        routes: [
          GoRoute(
            path: RouteNames.mentorDashboard,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Mentor Overview Dashboard',
              loopReference: 'Loop 6 (Mentor Profile & Verification)',
              icon: Icons.dashboard_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.mentorPrograms,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Program Management',
              loopReference: 'Loop 10 (Programs CRUD)',
              icon: Icons.auto_stories_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.mentorCohorts,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Cohort Scheduling',
              loopReference: 'Loop 11 (Cohort Scheduling)',
              icon: Icons.date_range_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.mentorStudents,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Student Roster',
              loopReference: 'Loop 12 (Enrollment Roster)',
              icon: Icons.groups_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.mentorLearning,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Curriculum & Content Management',
              loopReference: 'Loop 18 (Modules & Lessons CRUD)',
              icon: Icons.menu_book_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.mentorCommunity,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Community Moderation',
              loopReference: 'Loop 26 (Community Moderation)',
              icon: Icons.forum_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.mentorBooking,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Consultation Availability',
              loopReference: 'Loop 28 (Booking & Slots)',
              icon: Icons.event_available_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.mentorLiveSessions,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Live Video Sessions (Jitsi)',
              loopReference: 'Loop 29 (Live Sessions)',
              icon: Icons.video_camera_front_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.mentorPrayerRoom,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Mentor Prayer Responses',
              loopReference: 'Loop 27 (Prayer Room)',
              icon: Icons.volunteer_activism_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.mentorStore,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Digital Product Store',
              loopReference: 'Loop 31 (Digital Store)',
              icon: Icons.storefront_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.mentorEvents,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Event Management',
              loopReference: 'Loop 32 (Events & Ticketing)',
              icon: Icons.event_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.mentorPayouts,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Payouts & Earnings',
              loopReference: 'Loop 15 (Payouts)',
              icon: Icons.payments_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.mentorAnalytics,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Mentor Analytics',
              loopReference: 'Loop 36 (Mentor Analytics)',
              icon: Icons.insights_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.mentorProfile,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Mentor Public Profile Settings',
              loopReference: 'Loop 6 (Mentor Profile)',
              icon: Icons.person_rounded,
            ),
          ),
        ],
      ),

      // ── Admin Shell Route Tree ────────────────────────────────
      ShellRoute(
        builder: (context, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: RouteNames.adminDashboard,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Admin Dashboard Overview',
              loopReference: 'Loop 9 (Admin Management)',
              icon: Icons.space_dashboard_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.adminVerification,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Mentor Verification Queue',
              loopReference: 'Loop 9 (Verification Queue)',
              icon: Icons.verified_user_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.adminUsers,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'User Management',
              loopReference: 'Loop 9 (User Management)',
              icon: Icons.manage_accounts_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.adminPrograms,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Programs Oversight',
              loopReference: 'Loop 10 (Programs)',
              icon: Icons.auto_stories_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.adminPayments,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Payment Transactions & Reconciliation',
              loopReference: 'Loop 14 (Payment Reconciliation)',
              icon: Icons.account_balance_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.adminCommunity,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Abuse & Content Queue',
              loopReference: 'Loop 26 (Moderation)',
              icon: Icons.report_problem_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.adminEvents,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Events Oversight',
              loopReference: 'Loop 32 (Events)',
              icon: Icons.event_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.adminAnalytics,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Platform Analytics',
              loopReference: 'Loop 37 (Admin Analytics)',
              icon: Icons.analytics_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.adminAuditLog,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'System Audit Log',
              loopReference: 'Loop 38 (Audit Logging)',
              icon: Icons.history_rounded,
            ),
          ),
          GoRoute(
            path: RouteNames.adminSettings,
            builder: (context, state) => const PlaceholderFeatureScreen(
              featureName: 'Platform Settings',
              loopReference: 'Loop 42 (Security & Settings)',
              icon: Icons.settings_rounded,
            ),
          ),
        ],
      ),

      // ── Dev Style Guide Route ─────────────────────────────────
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
