import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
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

  runApp(const ProviderScope(child: KingdomMentorApp()));
}

final _router = GoRouter(
  initialLocation: '/discovery',
  errorBuilder: (context, state) {
    // Graceful error fallback for OAuth redirect query parameters
    final uriStr = state.uri.toString();
    if (uriStr.contains('error') || uriStr.contains('code=')) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 550),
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
                  const Icon(Icons.info_outline, color: AppTheme.warningAmber, size: 56),
                  const SizedBox(height: 16),
                  Text('Authentication Redirect Notice', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
                  const SizedBox(height: 12),
                  Text(
                    'If you see "Unable to exchange external code", ensure "Skip nonce checks" is enabled in Supabase Provider settings.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(color: AppTheme.textMuted, height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () => context.go('/login'),
                        child: const Text('Back to Login'),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: () => context.go('/discovery'),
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Page Not Found', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/discovery'),
              child: const Text('Return Home'),
            ),
          ],
        ),
      ),
    );
  },
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const ProgramDiscoveryScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignupScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const MentorProfileScreen(),
    ),
    GoRoute(
      path: '/mentor/apply',
      builder: (context, state) => const MentorOnboardingScreen(),
    ),
    GoRoute(
      path: '/admin/queue',
      builder: (context, state) => const AdminVerificationQueueScreen(),
    ),
    GoRoute(
      path: '/discovery',
      builder: (context, state) => const ProgramDiscoveryScreen(),
    ),
    GoRoute(
      path: '/programs/create',
      builder: (context, state) => const MentorProgramBuilderScreen(),
    ),
    GoRoute(
      path: '/programs/:id',
      builder: (context, state) => ProgramDetailScreen(programId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/cohort/:id',
      builder: (context, state) => CohortDashboardScreen(programId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/checkout',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return CheckoutScreen(
          programId: extra['programId'] ?? '',
          price: (extra['price'] as num?)?.toDouble() ?? 0.0,
          title: extra['title'] ?? 'Mentorship Program',
        );
      },
    ),
    GoRoute(
      path: '/payment/status/:providerTxId',
      builder: (context, state) => PaymentStatusScreen(providerTxId: state.pathParameters['providerTxId']!),
    ),
    GoRoute(
      path: '/mentor/earnings',
      builder: (context, state) => const MentorEarningsScreen(),
    ),
    GoRoute(
      path: '/community/:programId',
      builder: (context, state) => CommunityFeedScreen(programId: state.pathParameters['programId']!),
    ),
    GoRoute(
      path: '/community/post/:postId',
      builder: (context, state) => PostDetailScreen(postId: state.pathParameters['postId']!),
    ),
    GoRoute(
      path: '/curriculum/:programId',
      builder: (context, state) => CurriculumPlayerScreen(programId: state.pathParameters['programId']!),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const StudentDashboardScreen(),
    ),
    GoRoute(
      path: '/verify/:code',
      builder: (context, state) => PublicCertificateVerificationScreen(verificationCode: state.pathParameters['code']!),
    ),
    GoRoute(
      path: '/booking/availability',
      builder: (context, state) => const MentorAvailabilityScreen(),
    ),
    GoRoute(
      path: '/booking/calendar/:mentorId',
      builder: (context, state) => ConsultationBookingCalendarScreen(mentorId: state.pathParameters['mentorId']!),
    ),
    GoRoute(
      path: '/live/:sessionId',
      builder: (context, state) => LiveSessionPlayerScreen(sessionId: state.pathParameters['sessionId']!),
    ),
    GoRoute(
      path: '/prayer',
      builder: (context, state) => const PrayerRoomScreen(),
    ),
    GoRoute(
      path: '/store',
      builder: (context, state) => const DigitalStoreMarketplaceScreen(),
    ),
    GoRoute(
      path: '/store/library',
      builder: (context, state) => const MyDigitalLibraryScreen(),
    ),
    GoRoute(
      path: '/events',
      builder: (context, state) => const EventDiscoveryScreen(),
    ),
    GoRoute(
      path: '/events/tickets',
      builder: (context, state) => const MyTicketsScreen(),
    ),
    GoRoute(
      path: '/events/scanner',
      builder: (context, state) => const StaffTicketScannerScreen(),
    ),
    GoRoute(
      path: '/notifications/preferences',
      builder: (context, state) => const NotificationPreferencesScreen(),
    ),
    GoRoute(
      path: '/admin/dashboard',
      builder: (context, state) => const AdminDashboardScreen(),
    ),
    GoRoute(
      path: '/mentor/analytics',
      builder: (context, state) => const MentorAnalyticsScreen(),
    ),
    GoRoute(
      path: '/ai/chat',
      builder: (context, state) => const DiscipleAssistantChatScreen(),
    ),
    GoRoute(
      path: '/ai/search',
      builder: (context, state) => const SermonSemanticSearchView(),
    ),
  ],
);

class KingdomMentorApp extends StatelessWidget {
  const KingdomMentorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'KingdomMentor',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: _router,
    );
  }
}
