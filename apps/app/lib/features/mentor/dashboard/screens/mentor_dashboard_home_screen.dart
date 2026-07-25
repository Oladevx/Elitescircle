import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/live_sessions/widgets/create_live_class_modal.dart';
import 'package:elites_circle_app/shared/widgets/ec_animated_counter.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';

/// Premium 2026 SaaS Mentor Dashboard (Raycast / Stripe / Linear Aesthetic)
/// Designed for high performance, smooth animations, and responsive layouts.
class MentorDashboardHomeScreen extends StatefulWidget {
  const MentorDashboardHomeScreen({super.key});

  @override
  State<MentorDashboardHomeScreen> createState() => _MentorDashboardHomeScreenState();
}

class _MentorDashboardHomeScreenState extends State<MentorDashboardHomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _staggerCtrl;
  late final List<Animation<double>> _itemFades;

  final List<Map<String, dynamic>> _activities = [
    {
      'id': 'act_1',
      'studentName': 'Sarah Jenkins',
      'action': 'submitted Module 2 Assignment: Covenant Leadership',
      'timestamp': '12m ago',
      'type': 'submission',
      'initial': 'S',
    },
    {
      'id': 'act_2',
      'studentName': 'David K. O\'Connor',
      'action': 'booked a 1-on-1 Executive Strategy Session',
      'timestamp': '45m ago',
      'type': 'booking',
      'initial': 'D',
    },
    {
      'id': 'act_3',
      'studentName': 'Rachel Vance',
      'action': 'asked a question in Kingdom Economics Cohort',
      'timestamp': '2h ago',
      'type': 'question',
      'initial': 'R',
    },
  ];

  final List<Map<String, dynamic>> _upcomingSessions = [
    {
      'id': 'sess_1',
      'title': 'Kingdom Economics & Wealth Transfer #04',
      'time': 'Today, 4:00 PM EST',
      'cohort': 'Cohort Alpha (24 enrolled)',
      'isLiveNow': false,
    },
    {
      'id': 'sess_2',
      'title': 'Executive Prayer & Prophetic Alignment',
      'time': 'Tomorrow, 7:00 AM EST',
      'cohort': 'Cohort Beta (18 enrolled)',
      'isLiveNow': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _staggerCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _itemFades = List.generate(6, (i) => Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _staggerCtrl, curve: Interval(i * 0.1, 0.5 + i * 0.1, curve: Curves.easeOut)),
    ));
    WidgetsBinding.instance.addPostFrameCallback((_) => _staggerCtrl.forward());
  }

  @override
  void dispose() {
    _staggerCtrl.dispose();
    super.dispose();
  }

  Widget _fadeItem(int index, Widget child) => FadeTransition(
    opacity: _itemFades[index.clamp(0, _itemFades.length - 1)],
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 900;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // ── 1. Hero & Welcome Section ────────────────────────────────────────
        SliverToBoxAdapter(
          child: _fadeItem(0, Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF7C3AED).withValues(alpha: isDark ? 0.25 : 0.08),
                    const Color(0xFF5B21B6).withValues(alpha: isDark ? 0.12 : 0.03),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(color: primary.withValues(alpha: 0.25), width: 1),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05), blurRadius: 20, offset: const Offset(0, 8)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10, height: 10,
                        decoration: const BoxDecoration(
                          color: Color(0xFF34D399),
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Color(0xFF34D399), blurRadius: 6, spreadRadius: 1)],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('LIVE ONLINE • MENTOR CONSOLE ACTIVE',
                        style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: const Color(0xFF34D399), letterSpacing: 0.8)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Good afternoon, Dr. Emmanuel Vance',
                    style: GoogleFonts.plusJakartaSans(fontSize: isDesktop ? 22 : 18, fontWeight: FontWeight.w800, letterSpacing: -0.5,
                      color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                  const SizedBox(height: 4),
                  Text('You have 1 live session scheduled today and 3 pending student reviews.',
                    style: GoogleFonts.inter(fontSize: 13, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ECButton(
                        label: 'Create Live Class',
                        icon: Icons.video_call_rounded,
                        size: ECButtonSize.small,
                        onPressed: () => CreateLiveClassModal.show(context),
                      ),
                      ECButton(
                        label: 'Create Cohort',
                        icon: Icons.add_rounded,
                        variant: ECButtonVariant.secondary,
                        size: ECButtonSize.small,
                        onPressed: () => context.go(RouteNames.mentorCohorts),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )),
        ),

        // ── 2. KPI Metrics Grid ──────────────────────────────────────────────
        SliverToBoxAdapter(
          child: _fadeItem(1, Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: _MentorKpiRow(isDark: isDark, primary: primary),
          )),
        ),

        // ── 3. Upcoming Sessions & Feed Grid ─────────────────────────────────
        SliverToBoxAdapter(
          child: _fadeItem(2, Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Upcoming Live Sessions',
                      style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700,
                        color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                    TextButton(
                      onPressed: () => context.go(RouteNames.mentorLiveSessions),
                      style: TextButton.styleFrom(
                        foregroundColor: primary,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        textStyle: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                      child: const Text('Manage Rooms →'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ..._upcomingSessions.map((sess) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Icon(Icons.video_camera_front_rounded, size: 20, color: primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(sess['title'] as String, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600,
                                color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                              Text('${sess['time']} • ${sess['cohort']}', style: GoogleFonts.inter(fontSize: 11,
                                color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight),
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        ECButton(
                          label: 'Launch',
                          size: ECButtonSize.small,
                          onPressed: () => context.go(RouteNames.mentorLiveSessions),
                        ),
                      ],
                    ),
                  ),
                )),
              ],
            ),
          )),
        ),

        // ── 4. Student Submissions & Activity ────────────────────────────────
        SliverToBoxAdapter(
          child: _fadeItem(3, Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Recent Activity Feed',
                  style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700,
                    color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                const SizedBox(height: 8),
                ..._activities.map((act) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: primary.withValues(alpha: 0.2),
                          child: Text(act['initial'] as String,
                            style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: primary)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RichText(
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                text: TextSpan(
                                  style: GoogleFonts.inter(fontSize: 12, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
                                  children: [
                                    TextSpan(text: '${act['studentName']} ', style: const TextStyle(fontWeight: FontWeight.w700)),
                                    TextSpan(text: act['action'] as String),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(act['timestamp'] as String, style: GoogleFonts.inter(fontSize: 10,
                          color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                      ],
                    ),
                  ),
                )),
              ],
            ),
          )),
        ),

        // ── 5. Financial & Quick Actions Summary ──────────────────────────────
        SliverToBoxAdapter(
          child: _fadeItem(4, Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  const Color(0xFFB45309).withValues(alpha: isDark ? 0.15 : 0.06),
                  const Color(0xFFD97706).withValues(alpha: isDark ? 0.08 : 0.03),
                ]),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: const Color(0xFFD97706).withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(gradient: AppGradients.kingdomGold, borderRadius: BorderRadius.circular(AppRadius.sm)),
                    child: const Icon(Icons.payments_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Monthly Payout Readiness', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600,
                          color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                        Text('Next transfer scheduled for Aug 1st • \$14,850.00 Net',
                          style: GoogleFonts.inter(fontSize: 11, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ECButton(
                    label: 'Payouts',
                    variant: ECButtonVariant.gold,
                    size: ECButtonSize.small,
                    onPressed: () => context.go(RouteNames.mentorPayouts),
                  ),
                ],
              ),
            ),
          )),
        ),

        SliverToBoxAdapter(child: SizedBox(height: 80 + bottomPad)),
      ],
    );
  }
}

class _MentorKpiRow extends StatelessWidget {
  const _MentorKpiRow({required this.isDark, required this.primary});
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    final items = [
      (14850, '\$14,850', 'Gross Revenue', Icons.payments_outlined, AppTheme.secondaryDark, true),
      (48, '48', 'Active Students', Icons.groups_outlined, primary, false),
      (3, '3', 'Programs Live', Icons.auto_stories_outlined, const Color(0xFF34D399), false),
      (12, '12h', 'Hours Streamed', Icons.timer_outlined, const Color(0xFF8B5CF6), false),
    ];

    return LayoutBuilder(
      builder: (_, constraints) {
        final itemW = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: items.map((item) => SizedBox(
            width: itemW,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(
                          color: item.$5.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Icon(item.$4, size: 16, color: item.$5),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF34D399).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text('+18.4%', style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w700, color: const Color(0xFF34D399))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (item.$6)
                    Text('\$14,850', style: GoogleFonts.plusJakartaSans(
                      fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5,
                      color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight,
                    ))
                  else
                    ECAnimatedCounter(
                      value: item.$1,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5,
                        color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight,
                      ),
                    ),
                  const SizedBox(height: 2),
                  Text(item.$3, style: GoogleFonts.inter(fontSize: 11,
                    color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          )).toList(),
        );
      },
    );
  }
}
