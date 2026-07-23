import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/core/widgets/app_shell.dart';
import 'package:kingdommentor_app/features/home/presentation/screens/home_screen.dart';
import 'package:kingdommentor_app/features/auth/presentation/screens/login_screen.dart';
import 'package:kingdommentor_app/features/auth/presentation/screens/signup_screen.dart';
import 'package:kingdommentor_app/features/auth/presentation/screens/mentor_profile_screen.dart';
import 'package:kingdommentor_app/features/auth/presentation/screens/mentor_onboarding_screen.dart';
import 'package:kingdommentor_app/features/auth/presentation/screens/admin_verification_queue_screen.dart';
import 'package:kingdommentor_app/features/programs/presentation/screens/program_discovery_screen.dart';
import 'package:kingdommentor_app/features/programs/presentation/screens/program_detail_screen.dart';
import 'package:kingdommentor_app/features/programs/presentation/screens/mentor_program_builder_screen.dart';
import 'package:kingdommentor_app/features/programs/presentation/screens/cohort_dashboard_screen.dart';
import 'package:kingdommentor_app/features/payments/presentation/screens/checkout_screen.dart';
import 'package:kingdommentor_app/features/payments/presentation/screens/payment_status_screen.dart';
import 'package:kingdommentor_app/features/payments/presentation/screens/mentor_earnings_screen.dart';
import 'package:kingdommentor_app/features/community/presentation/screens/community_feed_screen.dart';
import 'package:kingdommentor_app/features/community/presentation/screens/post_detail_screen.dart';
import 'package:kingdommentor_app/features/learning/presentation/screens/curriculum_player_screen.dart';
import 'package:kingdommentor_app/features/certificates/presentation/screens/student_dashboard_screen.dart';
import 'package:kingdommentor_app/features/certificates/presentation/screens/public_certificate_verification_screen.dart';
import 'package:kingdommentor_app/features/booking/presentation/screens/mentor_availability_screen.dart';
import 'package:kingdommentor_app/features/booking/presentation/screens/consultation_booking_calendar_screen.dart';
import 'package:kingdommentor_app/features/live/presentation/screens/live_session_player_screen.dart';
import 'package:kingdommentor_app/features/prayer/presentation/screens/prayer_room_screen.dart';
import 'package:kingdommentor_app/features/store/presentation/screens/digital_store_marketplace_screen.dart';
import 'package:kingdommentor_app/features/store/presentation/screens/my_digital_library_screen.dart';
import 'package:kingdommentor_app/features/events/presentation/screens/event_discovery_screen.dart';
import 'package:kingdommentor_app/features/events/presentation/screens/my_tickets_screen.dart';
import 'package:kingdommentor_app/features/events/presentation/screens/staff_ticket_scanner_screen.dart';
import 'package:kingdommentor_app/features/notifications/presentation/screens/notification_preferences_screen.dart';
import 'package:kingdommentor_app/features/analytics/presentation/screens/admin_dashboard_screen.dart';
import 'package:kingdommentor_app/features/analytics/presentation/screens/mentor_analytics_screen.dart';
import 'package:kingdommentor_app/features/ai/presentation/screens/disciple_assistant_chat_screen.dart';
import 'package:kingdommentor_app/features/ai/presentation/screens/sermon_semantic_search_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: const String.fromEnvironment(
      'SUPABASE_URL',
      defaultValue: 'https://dwpbrskrkiargxdehpsd.supabase.co',
    ),
    anonKey: const String.fromEnvironment(
      'SUPABASE_ANON_KEY',
      defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImR3cGJyc2tya2lhcmd4ZGVocHNkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQ2NzUwODYsImV4cCI6MjEwMDI1MTA4Nn0.CYeK-VwXcQJavwDSaJLtachBfV6gspFdB0D7P3Fm2oo',
    ),
  );

  runApp(const ProviderScope(child: ElitesCircleApp()));
}

// ─── Smooth page transition ──────────────────────────────────────────────────
CustomTransitionPage<T> _fadeThrough<T>(BuildContext ctx, GoRouterState state, Widget child) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 280),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      );
    },
  );
}

// ─── Router ──────────────────────────────────────────────────────────────────
final _router = GoRouter(
  initialLocation: '/home',
  errorBuilder: (context, state) {
    final uriStr = state.uri.toString();
    if (uriStr.contains('error') || uriStr.contains('code=')) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 520),
              padding: const EdgeInsets.all(36),
              margin: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.cardNavy,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.glassBorder),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.info_outline, color: AppTheme.warningAmber, size: 52),
                  const SizedBox(height: 16),
                  Text('Authentication Notice',
                      style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
                  const SizedBox(height: 12),
                  Text(
                    'If you see "Unable to exchange external code", ensure "Skip nonce checks" is enabled in Supabase Provider settings.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(color: AppTheme.textMuted, height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          try {
                            // Full web URL clean redirect to strip ?error= query params
                            html.window.location.href = '${html.window.location.origin}/#/login';
                          } catch (_) {
                            context.go('/login');
                          }
                        },
                        child: const Text('Back to Login'),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          try {
                            html.window.location.href = '${html.window.location.origin}/#/home';
                          } catch (_) {
                            context.go('/home');
                          }
                        },
                        child: const Text('Go Home'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.search_off, size: 64, color: AppTheme.textMuted),
          const SizedBox(height: 16),
          Text('Page Not Found', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: () => context.go('/home'), child: const Text('Return Home')),
        ]),
      ),
    );
  },
  routes: [
    // ── Auth routes (no shell) ──────────────────────────────────────────
    GoRoute(
      path: '/login',
      pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const LoginScreen()),
    ),
    GoRoute(
      path: '/signup',
      pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const SignupScreen()),
    ),
    GoRoute(
      path: '/verify/:code',
      pageBuilder: (ctx, state) => _fadeThrough(
          ctx, state, PublicCertificateVerificationScreen(verificationCode: state.pathParameters['code']!)),
    ),

    // ── Main app routes wrapped in AppShell ─────────────────────────────
    ShellRoute(
      builder: (context, state, child) {
        return AppShell(location: state.uri.toString(), child: child);
      },
      routes: [
        GoRoute(
          path: '/',
          redirect: (_, __) => '/home',
        ),
        GoRoute(
          path: '/home',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const HomeScreen()),
        ),
        GoRoute(
          path: '/discovery',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const ProgramDiscoveryScreen()),
        ),
        GoRoute(
          path: '/profile',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const MentorProfileScreen()),
        ),
        GoRoute(
          path: '/mentor/apply',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const MentorOnboardingScreen()),
        ),
        GoRoute(
          path: '/admin/queue',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const AdminVerificationQueueScreen()),
        ),
        GoRoute(
          path: '/programs/create',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const MentorProgramBuilderScreen()),
        ),
        GoRoute(
          path: '/programs/:id',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state,
              ProgramDetailScreen(programId: state.pathParameters['id']!)),
        ),
        GoRoute(
          path: '/cohort/:id',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state,
              CohortDashboardScreen(programId: state.pathParameters['id']!)),
        ),
        GoRoute(
          path: '/checkout',
          pageBuilder: (ctx, state) {
            final extra = state.extra as Map<String, dynamic>? ?? {};
            return _fadeThrough(
              ctx, state,
              CheckoutScreen(
                programId: extra['programId'] ?? '',
                price: (extra['price'] as num?)?.toDouble() ?? 0.0,
                title: extra['title'] ?? 'Mentorship Program',
              ),
            );
          },
        ),
        GoRoute(
          path: '/payment/status/:providerTxId',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state,
              PaymentStatusScreen(providerTxId: state.pathParameters['providerTxId']!)),
        ),
        GoRoute(
          path: '/mentor/earnings',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const MentorEarningsScreen()),
        ),
        GoRoute(
          path: '/community/:programId',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state,
              CommunityFeedScreen(programId: state.pathParameters['programId']!)),
        ),
        GoRoute(
          path: '/community/post/:postId',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state,
              PostDetailScreen(postId: state.pathParameters['postId']!)),
        ),
        GoRoute(
          path: '/curriculum/:programId',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state,
              CurriculumPlayerScreen(programId: state.pathParameters['programId']!)),
        ),
        GoRoute(
          path: '/dashboard',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const StudentDashboardScreen()),
        ),
        GoRoute(
          path: '/booking/availability',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const MentorAvailabilityScreen()),
        ),
        GoRoute(
          path: '/booking/calendar/:mentorId',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state,
              ConsultationBookingCalendarScreen(mentorId: state.pathParameters['mentorId']!)),
        ),
        GoRoute(
          path: '/live/:sessionId',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state,
              LiveSessionPlayerScreen(sessionId: state.pathParameters['sessionId']!)),
        ),
        GoRoute(
          path: '/prayer',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const PrayerRoomScreen()),
        ),
        GoRoute(
          path: '/store',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const DigitalStoreMarketplaceScreen()),
        ),
        GoRoute(
          path: '/store/library',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const MyDigitalLibraryScreen()),
        ),
        GoRoute(
          path: '/events',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const EventDiscoveryScreen()),
        ),
        GoRoute(
          path: '/events/tickets',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const MyTicketsScreen()),
        ),
        GoRoute(
          path: '/events/scanner',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const StaffTicketScannerScreen()),
        ),
        GoRoute(
          path: '/notifications/preferences',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const NotificationPreferencesScreen()),
        ),
        GoRoute(
          path: '/admin/dashboard',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const AdminDashboardScreen()),
        ),
        GoRoute(
          path: '/mentor/analytics',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const MentorAnalyticsScreen()),
        ),
        GoRoute(
          path: '/ai/chat',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const DiscipleAssistantChatScreen()),
        ),
        GoRoute(
          path: '/ai/search',
          pageBuilder: (ctx, state) => _fadeThrough(ctx, state, const SermonSemanticSearchView()),
        ),
      ],
    ),
  ],
);

class ElitesCircleApp extends StatelessWidget {
  const ElitesCircleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'ElitesCircle',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: _router,
    );
  }
}
