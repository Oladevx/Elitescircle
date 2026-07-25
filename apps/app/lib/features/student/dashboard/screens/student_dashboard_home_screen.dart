import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_card.dart';

/// 2026 SaaS Student Dashboard Home Screen (Linear / Stripe Standard)
class StudentDashboardHomeScreen extends StatefulWidget {
  const StudentDashboardHomeScreen({super.key});

  @override
  State<StudentDashboardHomeScreen> createState() => _StudentDashboardHomeScreenState();
}

class _StudentDashboardHomeScreenState extends State<StudentDashboardHomeScreen> {
  final String _studentName = 'Sarah Jenkins';
  final int _overallProgress = 65;

  final List<Map<String, dynamic>> _enrolledPrograms = [
    {
      'id': 'prog_1',
      'title': 'Executive Elites Leadership & Discipleship',
      'mentorName': 'Dr. Emmanuel Vance',
      'completionPercentage': 80,
    },
    {
      'id': 'prog_2',
      'title': 'Biblical Theology & Covenant Formation',
      'mentorName': 'Pastor Hannah Wright',
      'completionPercentage': 50,
    },
  ];

  final List<Map<String, dynamic>> _certificates = [
    {
      'id': 'cert_1',
      'verifyCode': 'EC-2026-8F92A1',
      'programTitle': 'Foundations of Elites Circleship',
      'issuedAt': '2026-07-20',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hasEnrollments = _enrolledPrograms.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Overview & Learning',
          style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () => context.go(RouteNames.studentNotifications),
            tooltip: 'Notifications',
          ),
        ],
      ),
      body: !hasEnrollments
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20.0),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6366F1).withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.school_rounded, size: 56, color: Color(0xFF6366F1)),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Welcome to ElitesCircle!',
                      style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Explore curated programs from verified ElitesCircle mentors to begin your leadership journey.',
                      style: GoogleFonts.inter(fontSize: 14, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ECButton(
                      label: 'Browse Program Catalog',
                      icon: Icons.explore_rounded,
                      onPressed: () => context.go(RouteNames.studentMentors),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero Welcome Card
                  ECCard(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: const Color(0xFF6366F1).withValues(alpha: 0.2),
                          child: Text(
                            _studentName.substring(0, 1),
                            style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 22, color: const Color(0xFF6366F1)),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome back, $_studentName',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Overall Completion Rate across ${_enrolledPrograms.length} active programs',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        ECBadge(
                          label: '$_overallProgress% COMPLETED',
                          variant: ECBadgeVariant.primary,
                          useMonospace: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Upcoming Live Sessions (Hero Banner)
                  ECCard(
                    title: 'Live Cohort Classroom',
                    subtitle: 'Scheduled interactive video session with mentor',
                    icon: Icons.video_call_rounded,
                    iconColor: const Color(0xFF10B981),
                    action: const ECBadge(
                      label: 'LIVE IN 2 DAYS',
                      variant: ECBadgeVariant.live,
                      isLive: true,
                      useMonospace: true,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Weekly Live Mentorship & Q&A',
                                style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Host: Dr. Emmanuel Vance • Cohort #04',
                                style: GoogleFonts.inter(fontSize: 13, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        ECButton(
                          label: 'Join Room',
                          size: ECButtonSize.small,
                          onPressed: () => context.go(RouteNames.studentBookings),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Enrolled Programs Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Enrolled Programs (${_enrolledPrograms.length})',
                        style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      ECButton(
                        label: 'View All',
                        variant: ECButtonVariant.ghost,
                        size: ECButtonSize.small,
                        onPressed: () => context.go(RouteNames.studentPrograms),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ..._enrolledPrograms.map((prog) {
                    final pct = prog['completionPercentage'] as int;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: ECCard(
                        onTap: () {},
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF6366F1).withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.menu_book_rounded, size: 18, color: Color(0xFF6366F1)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        prog['title'] as String,
                                        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        'Mentor: ${prog['mentorName']}',
                                        style: GoogleFonts.inter(fontSize: 12, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '$pct%',
                                  style: GoogleFonts.jetBrainsMono(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF6366F1)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: pct / 100.0,
                                color: const Color(0xFF6366F1),
                                backgroundColor: isDark ? const Color(0xFF1E2028) : const Color(0xFFE2E8F0),
                                minHeight: 6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 24),

                  // Earned Certificates Shelf
                  if (_certificates.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Verified Certificates (${_certificates.length})',
                          style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const Icon(Icons.workspace_premium_rounded, color: Color(0xFFF59E0B)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ..._certificates.map((cert) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: ECCard(
                          onTap: () {},
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(Icons.verified_rounded, color: Color(0xFFF59E0B), size: 28),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      cert['programTitle'] as String,
                                      style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Verification Code: ${cert['verifyCode']} • Issued ${cert['issuedAt']}',
                                      style: GoogleFonts.jetBrainsMono(fontSize: 11, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_downward_rounded, color: Color(0xFFF59E0B), size: 18),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
    );
  }
}
