import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/features/admin/screens/admin_payouts_screen.dart';
import 'package:elites_circle_app/features/admin/screens/admin_user_management_screen.dart';
import 'package:elites_circle_app/features/admin/screens/admin_verification_queue_screen.dart';
import 'package:elites_circle_app/features/auth/screens/auth_callback_screen.dart';
import 'package:elites_circle_app/features/auth/screens/forgot_password_screen.dart';
import 'package:elites_circle_app/features/auth/screens/login_screen.dart';
import 'package:elites_circle_app/features/auth/screens/mentor_application_screen.dart';
import 'package:elites_circle_app/features/auth/screens/signup_screen.dart';
import 'package:elites_circle_app/features/auth/screens/splash_screen.dart';
import 'package:elites_circle_app/features/auth/screens/verify_email_screen.dart';
import 'package:elites_circle_app/features/certificates/screens/public_verify_certificate_screen.dart';
import 'package:elites_circle_app/features/booking/screens/mentor_availability_screen.dart';
import 'package:elites_circle_app/features/booking/screens/student_booking_screen.dart';
import 'package:elites_circle_app/features/live_sessions/screens/jitsi_meeting_screen.dart';
import 'package:elites_circle_app/features/digital_store/screens/digital_store_catalog_screen.dart';
import 'package:elites_circle_app/features/events/screens/events_list_screen.dart';
import 'package:elites_circle_app/features/notifications/screens/notifications_screen.dart';
import 'package:elites_circle_app/features/notification_preferences/screens/notification_preferences_screen.dart';
import 'package:elites_circle_app/features/mentor_analytics/screens/mentor_analytics_dashboard_screen.dart';
import 'package:elites_circle_app/features/admin_analytics/screens/admin_analytics_dashboard_screen.dart';
import 'package:elites_circle_app/features/audit_logs/screens/admin_audit_logs_screen.dart';
import 'package:elites_circle_app/features/study_materials/screens/study_materials_screen.dart';
import 'package:elites_circle_app/features/calls/screens/audio_call_screen.dart';
import 'package:elites_circle_app/features/calls/screens/call_history_screen.dart';
import 'package:elites_circle_app/features/security/screens/admin_security_dashboard_screen.dart';
import 'package:elites_circle_app/features/performance/screens/admin_performance_dashboard_screen.dart';
import 'package:elites_circle_app/features/accessibility/screens/admin_accessibility_dashboard_screen.dart';
import 'package:elites_circle_app/features/production_readiness/screens/admin_production_readiness_screen.dart';
import 'package:elites_circle_app/features/session_recording/screens/recording_playback_screen.dart';
import 'package:elites_circle_app/features/community/screens/community_feed_screen.dart';
import 'package:elites_circle_app/features/prayer_room/screens/prayer_room_screen.dart';
import 'package:elites_circle_app/features/moderation/screens/admin_report_queue_screen.dart';
import 'package:elites_circle_app/features/coupons/screens/mentor_coupons_screen.dart';
import 'package:elites_circle_app/features/dev/screens/style_guide_screen.dart';
import 'package:elites_circle_app/features/enrollments/screens/mentor_roster_screen.dart';
import 'package:elites_circle_app/features/enrollments/screens/student_my_programs_screen.dart';
import 'package:elites_circle_app/features/payouts/screens/mentor_payouts_screen.dart';
import 'package:elites_circle_app/features/profiles/screens/mentor_profile_editor_screen.dart';
import 'package:elites_circle_app/features/profiles/screens/student_profile_screen.dart';
import 'package:elites_circle_app/features/programs/screens/mentor_programs_list_screen.dart';
import 'package:elites_circle_app/features/student/dashboard/screens/student_dashboard_home_screen.dart';
import 'package:elites_circle_app/features/directory/screens/student_mentor_directory_screen.dart';
import 'package:elites_circle_app/features/landing/screens/landing_home_screen.dart';
import 'package:elites_circle_app/features/landing/screens/about_screen.dart';
import 'package:elites_circle_app/features/landing/screens/contact_screen.dart';
import 'package:elites_circle_app/features/landing/screens/public_pricing_screen.dart';
import 'package:elites_circle_app/features/landing/screens/public_mentors_screen.dart';
import 'package:elites_circle_app/features/mentor/dashboard/screens/mentor_dashboard_home_screen.dart';
import 'package:elites_circle_app/features/cohorts/screens/mentor_cohorts_screen.dart';
import 'package:elites_circle_app/features/curriculum/screens/mentor_curriculum_screen.dart';
import 'package:elites_circle_app/features/programs/screens/admin_programs_screen.dart';
import 'package:elites_circle_app/features/events/screens/admin_events_screen.dart';
import 'package:elites_circle_app/features/legal/screens/terms_screen.dart';
import 'package:elites_circle_app/features/legal/screens/privacy_screen.dart';
import 'package:elites_circle_app/features/support/screens/help_faq_screen.dart';
import 'package:elites_circle_app/features/status/screens/system_status_screen.dart';
import 'package:elites_circle_app/features/settings/screens/delete_account_screen.dart';
import 'package:elites_circle_app/features/error/screens/not_found_screen.dart';
import 'package:elites_circle_app/shared/layouts/admin_shell.dart';
import 'package:elites_circle_app/shared/layouts/mentor_shell.dart';
import 'package:elites_circle_app/shared/layouts/pending_verification_shell.dart';
import 'package:elites_circle_app/shared/layouts/student_shell.dart';
import 'package:elites_circle_app/state/auth/auth_notifier.dart';
import 'package:elites_circle_app/state/auth/auth_providers.dart';
import 'package:elites_circle_app/state/auth/auth_state.dart';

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

      final isPublicLanding = loc.startsWith('/landing');

      final isAuthRoute = loc == RouteNames.login ||
          loc == RouteNames.signup ||
          loc == RouteNames.forgotPassword;

      final isAllowedUnauthRoute = isAuthRoute ||
          isPublicLanding ||
          loc == RouteNames.authCallback ||
          loc == RouteNames.devStyleGuide;

      // Initial app load: resolve the session on the splash screen.
      if (auth is AuthInitial) {
        return loc == RouteNames.splash ? null : RouteNames.splash;
      }

      // A user-initiated action is in flight (sign in / sign up / sign out).
      // Stay on the current screen — redirecting mid-action used to kick users
      // off the auth forms to splash and then the landing page.
      if (auth is AuthLoading) {
        return null;
      }

      // Signup finished but the email is unconfirmed: show the
      // "check your inbox" screen regardless of where the user is.
      if (auth is AwaitingVerification) {
        return loc == RouteNames.verifyEmail ? null : RouteNames.verifyEmail;
      }

      if (auth is Unauthenticated || auth is AuthError) {
        if (loc.startsWith('/student')) return RouteNames.login;
        if (loc == RouteNames.verifyEmail || loc == RouteNames.splash) {
          return '/landing';
        }
        return isAllowedUnauthRoute ? null : '/landing';
      }

      if (auth is Authenticated) {
        // ── Role guards (fail-closed): enforce before any role home redirect.
        final role = auth.role;
        if (loc.startsWith('/admin') && role != 'admin') {
          return '/';
        }
        if (loc.startsWith('/mentor') &&
            role != 'mentor' &&
            role != 'admin') {
          return '/';
        }
        if (loc.startsWith('/student') && role.isEmpty) {
          return RouteNames.login;
        }

        if (!auth.isEmailVerified) {
          return loc == RouteNames.verifyEmail ? null : RouteNames.verifyEmail;
        }

        if (loc == RouteNames.verifyEmail ||
            isAuthRoute ||
            loc == RouteNames.splash ||
            isPublicLanding ||
            loc == RouteNames.authCallback) {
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
    errorBuilder: (context, state) => const NotFoundScreen(),
    routes: [
      GoRoute(
        path: RouteNames.terms,
        builder: (context, state) => const TermsScreen(),
      ),
      GoRoute(
        path: RouteNames.privacy,
        builder: (context, state) => const PrivacyScreen(),
      ),
      GoRoute(
        path: RouteNames.help,
        builder: (context, state) => const HelpFaqScreen(),
      ),
      GoRoute(
        path: RouteNames.status,
        builder: (context, state) => const SystemStatusScreen(),
      ),
      GoRoute(
        path: RouteNames.deleteAccount,
        builder: (context, state) => const DeleteAccountScreen(),
      ),
      GoRoute(
        path: RouteNames.publicVerifyCertificate,
        name: 'verify-certificate',
        builder: (context, state) => PublicVerifyCertificateScreen(
          certId: state.pathParameters['certId'] ?? '',
        ),
      ),
      // ── Public Marketing & Landing Page Routes ─────────────
      GoRoute(
        path: '/landing',
        name: 'landing',
        builder: (context, state) => const LandingHomeScreen(),
      ),
      GoRoute(
        path: '/landing/about',
        name: 'landing-about',
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: '/landing/pricing',
        name: 'landing-pricing',
        builder: (context, state) => const PublicPricingScreen(),
      ),
      GoRoute(
        path: '/landing/mentors',
        name: 'landing-mentors',
        builder: (context, state) => const PublicMentorsScreen(),
      ),
      GoRoute(
        path: '/landing/contact',
        name: 'landing-contact',
        builder: (context, state) => const ContactScreen(),
      ),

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
        builder: (context, state) => SignupScreen(
          initialRole: state.uri.queryParameters['role'],
          initialEmail: state.uri.queryParameters['email'],
        ),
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
      // OAuth callback — catches the return from Google/other providers.
      // The Supabase client auto-exchanges tokens from the URL during init;
      // this route exists so GoRouter has a valid landing page while the
      // auth state resolves.
      GoRoute(
        path: RouteNames.authCallback,
        name: 'auth-callback',
        builder: (context, state) => const AuthCallbackScreen(),
      ),
      // Mentor application form — accessible to authenticated students
      // who want to apply for the mentor role.
      GoRoute(
        path: RouteNames.mentorApplication,
        name: 'mentor-application',
        builder: (context, state) => const MentorApplicationScreen(),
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
            builder: (context, state) => const StudentDashboardHomeScreen(),
          ),
          GoRoute(
            path: RouteNames.studentMentors,
            builder: (context, state) => const StudentMentorDirectoryScreen(),
          ),
          GoRoute(
            path: RouteNames.studentPrograms,
            builder: (context, state) => const StudentMyProgramsScreen(),
          ),
          GoRoute(
            path: RouteNames.studentLearning,
            builder: (context, state) {
              final programId = state.pathParameters['programId'] ?? '';
              return StudyMaterialsScreen(lessonId: programId.isNotEmpty ? programId : 'les-101');
            },
          ),
          GoRoute(
            path: RouteNames.studentCommunity,
            builder: (context, state) {
              final programId = state.pathParameters['programId'] ?? '';
              return CommunityFeedScreen(mentorshipId: programId);
            },
          ),
          GoRoute(
            path: RouteNames.studentPrayerRoom,
            builder: (context, state) => const PrayerRoomScreen(),
          ),
          GoRoute(
            path: RouteNames.studentBookings,
            builder: (context, state) => const StudentBookingScreen(),
          ),
          GoRoute(
            path: RouteNames.studentLiveSessions,
            builder: (context, state) => const JitsiMeetingScreen(),
          ),
          GoRoute(
            path: '/student/recordings',
            builder: (context, state) => const RecordingPlaybackScreen(),
          ),
          GoRoute(
            path: RouteNames.studentStore,
            builder: (context, state) => const DigitalStoreCatalogScreen(),
          ),
          GoRoute(
            path: RouteNames.studentEvents,
            builder: (context, state) => const EventsListScreen(),
          ),
          GoRoute(
            path: RouteNames.studentNotifications,
            builder: (context, state) => const NotificationsScreen(),
          ),
          GoRoute(
            path: '/student/notifications/preferences',
            builder: (context, state) => const NotificationPreferencesScreen(),
          ),
          GoRoute(
            path: RouteNames.studentProfile,
            builder: (context, state) => const StudentProfileScreen(),
          ),
          GoRoute(
            path: '/student/calls',
            builder: (context, state) => const CallHistoryScreen(),
          ),
          GoRoute(
            path: '/calls/:id',
            builder: (context, state) =>
                AudioCallScreen(callId: state.pathParameters['id']!),
          ),
        ],
      ),

      // ── Mentor Shell Route Tree ───────────────────────────────
      ShellRoute(
        builder: (context, state, child) => MentorShell(child: child),
        routes: [
          GoRoute(
            path: RouteNames.mentorDashboard,
            builder: (context, state) => const MentorDashboardHomeScreen(),
          ),
          GoRoute(
            path: RouteNames.mentorPrograms,
            builder: (context, state) => const MentorProgramsListScreen(),
          ),
          GoRoute(
            path: RouteNames.mentorCohorts,
            builder: (context, state) => const MentorCohortsScreen(),
          ),
          GoRoute(
            path: RouteNames.mentorStudents,
            builder: (context, state) => const MentorRosterScreen(),
          ),
          GoRoute(
            path: RouteNames.mentorLearning,
            builder: (context, state) => const MentorCurriculumScreen(),
          ),
          GoRoute(
            path: RouteNames.mentorCommunity,
            builder: (context, state) => const CommunityFeedScreen(),
          ),
          GoRoute(
            path: RouteNames.mentorBooking,
            builder: (context, state) => const MentorAvailabilityScreen(),
          ),
          GoRoute(
            path: RouteNames.mentorLiveSessions,
            builder: (context, state) => const JitsiMeetingScreen(),
          ),
          GoRoute(
            path: RouteNames.mentorPrayerRoom,
            builder: (context, state) => const PrayerRoomScreen(),
          ),
          GoRoute(
            path: RouteNames.mentorStore,
            builder: (context, state) => const DigitalStoreCatalogScreen(),
          ),
          GoRoute(
            path: RouteNames.mentorEvents,
            builder: (context, state) => const EventsListScreen(),
          ),
          GoRoute(
            path: RouteNames.mentorPayouts,
            builder: (context, state) => const MentorPayoutsScreen(),
          ),
          GoRoute(
            path: RouteNames.mentorAnalytics,
            builder: (context, state) => const MentorAnalyticsDashboardScreen(),
          ),
          GoRoute(
            path: RouteNames.mentorProfile,
            builder: (context, state) => const MentorProfileEditorScreen(),
          ),
        ],
      ),

      // ── Admin Shell Route Tree ────────────────────────────────
      ShellRoute(
        builder: (context, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: RouteNames.adminDashboard,
            builder: (context, state) => const AdminAnalyticsDashboardScreen(),
          ),
          GoRoute(
            path: RouteNames.adminVerification,
            builder: (context, state) => const AdminVerificationQueueScreen(),
          ),
          GoRoute(
            path: RouteNames.adminUsers,
            builder: (context, state) => const AdminUserManagementScreen(),
          ),
          GoRoute(
            path: RouteNames.adminPrograms,
            builder: (context, state) => const AdminProgramsScreen(),
          ),
          GoRoute(
            path: RouteNames.adminPayments,
            builder: (context, state) => const AdminPayoutsScreen(),
          ),
          GoRoute(
            path: RouteNames.adminCommunity,
            builder: (context, state) => const AdminReportQueueScreen(),
          ),
          GoRoute(
            path: RouteNames.adminEvents,
            builder: (context, state) => const AdminEventsScreen(),
          ),
          GoRoute(
            path: RouteNames.adminAnalytics,
            builder: (context, state) => const AdminAnalyticsDashboardScreen(),
          ),
          GoRoute(
            path: RouteNames.adminAuditLog,
            builder: (context, state) => const AdminAuditLogsScreen(),
          ),
          GoRoute(
            path: RouteNames.adminSettings,
            builder: (context, state) => const AdminSecurityDashboardScreen(),
          ),
          GoRoute(
            path: '/admin/performance',
            builder: (context, state) => const AdminPerformanceDashboardScreen(),
          ),
          GoRoute(
            path: '/admin/accessibility',
            builder: (context, state) => const AdminAccessibilityDashboardScreen(),
          ),
          GoRoute(
            path: '/admin/production-readiness',
            builder: (context, state) => const AdminProductionReadinessScreen(),
          ),
        ],
      ),

      if (kDebugMode)
        GoRoute(
          path: RouteNames.devStyleGuide,
          name: 'dev-style-guide',
          builder: (context, state) => const StyleGuideScreen(),
        ),
    ],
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
