import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_animated_counter.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_card.dart';

/// Premium 2026 Student Dashboard — Royal Purple + Kingdom Gold.
/// Mobile-overflow safe: no unconstrained rows, Flexible/Expanded used carefully.
class StudentDashboardHomeScreen extends StatefulWidget {
  const StudentDashboardHomeScreen({super.key});

  @override
  State<StudentDashboardHomeScreen> createState() => _StudentDashboardHomeScreenState();
}

class _StudentDashboardHomeScreenState extends State<StudentDashboardHomeScreen>
    with TickerProviderStateMixin {
  String _studentName = '';
  int _overallProgress = 0;
  bool _isLoading = true;

  late final AnimationController _staggerCtrl;
  late final List<Animation<double>> _itemFades;

  List<Map<String, dynamic>> _enrolledPrograms = [];

  List<Map<String, dynamic>> _certificates = [];

  final List<Map<String, dynamic>> _activities = [];

  @override
  void initState() {
    super.initState();
    _staggerCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _itemFades = List.generate(6, (i) => Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _staggerCtrl, curve: Interval(i * 0.1, 0.5 + i * 0.1, curve: Curves.easeOut)),
    ));
    WidgetsBinding.instance.addPostFrameCallback((_) => _staggerCtrl.forward());
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }
      final display = (user.userMetadata?['display_name'] as String?)?.trim();
      final rows = await client
          .from('enrollments')
          .select('id, progress_percent, status, programs(id, title, mentor_name)')
          .eq('student_id', user.id);
      final programs = (rows as List).map((r) {
        final m = r as Map<String, dynamic>;
        final prog = (m['programs'] as Map<String, dynamic>?) ?? {};
        final pct = ((m['progress_percent'] as num?)?.toInt() ?? 0).clamp(0, 100);
        return {
          'title': prog['title'] ?? 'Program',
          'mentorName': prog['mentor_name'] ?? 'Mentor',
          'completionPercentage': pct,
        };
      }).toList();
      List<Map<String, dynamic>> certs = [];
      try {
        final crows = await client
            .from('certificates')
            .select('id, program_title, verify_code, issued_at')
            .eq('student_id', user.id);
        certs = (crows as List).map((r) {
          final m = r as Map<String, dynamic>;
          return {
            'programTitle': m['program_title'] ?? 'Program',
            'verifyCode': m['verify_code'] ?? '',
            'issuedAt': (m['issued_at'] as String?) ?? '',
          };
        }).toList();
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _studentName = display?.isNotEmpty == true ? display! : (user.email?.split('@').first ?? 'Student');
        _enrolledPrograms = programs;
        _certificates = certs;
        _overallProgress = programs.isEmpty
            ? 0
            : (programs.map((p) => p['completionPercentage'] as int).reduce((a, b) => a + b) / programs.length).round();
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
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
    final displayName = _studentName.isNotEmpty ? _studentName : 'Student';
    final hasEnrollments = _enrolledPrograms.isNotEmpty;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!hasEnrollments) return _EmptyState(isDark: isDark, primary: primary);

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // ── Greeting header ──────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: _fadeItem(0, Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              children: [
                // Avatar
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    gradient: AppGradients.royalPurple,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Center(
                    child: Text(displayName.substring(0, 1),
                      style: GoogleFonts.fraunces(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Welcome back 👋', style: GoogleFonts.manrope(fontSize: 12,
                        color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                      Text(displayName, style: GoogleFonts.fraunces(fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: -0.3,
                        color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                // Overall progress pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    gradient: AppGradients.electricPurple,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    boxShadow: AppShadows.purpleGlow(opacity: 0.25),
                  ),
                  child: Text('$_overallProgress% Done',
                    style: GoogleFonts.manrope(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
                ),
              ],
            ),
          )),
        ),

        // ── KPI metric cards ─────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: _fadeItem(1, Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: _KpiRow(
              isDark: isDark,
              primary: primary,
              enrolledCount: _enrolledPrograms.length,
              lessonCount: _enrolledPrograms.length * 4,
              streakDays: 0,
              certCount: _certificates.length,
            ),
          )),
        ),

        // ── Live session banner ──────────────────────────────────────────────
        SliverToBoxAdapter(
          child: _fadeItem(2, Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: _LiveSessionBanner(isDark: isDark, primary: primary),
          )),
        ),

        // ── Programs section ─────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: _fadeItem(3, Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Enrolled Programs', style: GoogleFonts.fraunces(fontSize: 16, fontWeight: FontWeight.w700,
                  color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                TextButton(
                  onPressed: () => context.go(RouteNames.studentPrograms),
                  style: TextButton.styleFrom(
                    foregroundColor: primary,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    textStyle: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                  child: const Text('View All →'),
                ),
              ],
            ),
          )),
        ),

        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) => _fadeItem(4, Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: _ProgramCard(program: _enrolledPrograms[i], isDark: isDark, primary: primary),
            )),
            childCount: _enrolledPrograms.length,
          ),
        ),

        // ── Recent Activity ──────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: _fadeItem(4, Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Text('Recent Activity', style: GoogleFonts.fraunces(fontSize: 16, fontWeight: FontWeight.w700,
              color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
          )),
        ),

        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) => _fadeItem(5, Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: _ActivityItem(activity: _activities[i], isDark: isDark, primary: primary),
            )),
            childCount: _activities.length,
          ),
        ),

        // ── Certificates section ─────────────────────────────────────────────
        if (_certificates.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _fadeItem(5, Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  Icon(Icons.workspace_premium_rounded, color: AppTheme.secondaryDark, size: 20),
                  const SizedBox(width: 8),
                  Text('Verified Certificates', style: GoogleFonts.fraunces(fontSize: 16, fontWeight: FontWeight.w700,
                    color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                ],
              ),
            )),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => _fadeItem(5, Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: _CertificateCard(cert: _certificates[i], isDark: isDark),
              )),
              childCount: _certificates.length,
            ),
          ),
        ],

        SliverToBoxAdapter(child: SizedBox(height: 80 + bottomPad)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// KPI Row — 4 animated metric tiles (mobile safe: LayoutBuilder)
// ─────────────────────────────────────────────────────────────────────────────
class _KpiRow extends StatelessWidget {
  const _KpiRow(
      {required this.isDark,
      required this.primary,
      required this.enrolledCount,
      this.lessonCount = 0,
      this.streakDays = 0,
      this.certCount = 0});
  final bool isDark;
  final Color primary;
  final int enrolledCount;
  final int lessonCount;
  final int streakDays;
  final int certCount;

  @override
  Widget build(BuildContext context) {
    final items = [
      (enrolledCount, 'Programs', Icons.school_outlined, primary),
      (lessonCount, 'Lessons', Icons.play_lesson_outlined, const Color(0xFF34D399)),
      (streakDays, 'Day Streak', Icons.local_fire_department_outlined, const Color(0xFFD97706)),
      (certCount, 'Certificates', Icons.workspace_premium_outlined, const Color(0xFFB45309)),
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
                          color: item.$4.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Icon(item.$3, size: 16, color: item.$4),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ECAnimatedCounter(
                    value: item.$1,
                    style: GoogleFonts.fraunces(
                      fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5,
                      color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(item.$2, style: GoogleFonts.manrope(fontSize: 12,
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

// ─────────────────────────────────────────────────────────────────────────────
// Live session banner
// ─────────────────────────────────────────────────────────────────────────────
class _LiveSessionBanner extends StatelessWidget {
  const _LiveSessionBanner({required this.isDark, required this.primary});
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF7C3AED).withValues(alpha: isDark ? 0.25 : 0.08),
            const Color(0xFF5B21B6).withValues(alpha: isDark ? 0.15 : 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: primary.withValues(alpha: 0.25), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: const Color(0xFF34D399).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(AppRadius.sm)),
            child: const Icon(Icons.headset_mic_rounded, color: Color(0xFF34D399), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: const Color(0xFFDC2626), borderRadius: BorderRadius.circular(AppRadius.full)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(width: 5, height: 5, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                          const SizedBox(width: 4),
                          Text('LIVE IN 2 DAYS', style: GoogleFonts.manrope(fontSize: 8, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 0.5)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Weekly Discipleship & Q&A', style: GoogleFonts.fraunces(fontSize: 14, fontWeight: FontWeight.w600,
                  color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('Live Audio Fellowship • Weekly Voice Room', style: GoogleFonts.manrope(fontSize: 12,
                  color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ECButton(label: 'Join', size: ECButtonSize.small, onPressed: () => context.go(RouteNames.studentBookings)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Program card
// ─────────────────────────────────────────────────────────────────────────────
class _ProgramCard extends StatelessWidget {
  const _ProgramCard({required this.program, required this.isDark, required this.primary});
  final Map<String, dynamic> program;
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    final pct = program['completionPercentage'] as int;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 36, height: 36,
                decoration: BoxDecoration(color: primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(AppRadius.sm)),
                child: Icon(Icons.menu_book_rounded, size: 18, color: primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(program['title'] as String, style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600,
                      color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                    Text('Mentor: ${program['mentorName']}', style: GoogleFonts.manrope(fontSize: 11,
                      color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text('$pct%', style: GoogleFonts.fraunces(fontSize: 16, fontWeight: FontWeight.w800, color: primary)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: pct / 100.0),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (_, value, __) => LinearProgressIndicator(
                value: value,
                color: primary,
                backgroundColor: primary.withValues(alpha: isDark ? 0.15 : 0.1),
                minHeight: 5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Activity item
// ─────────────────────────────────────────────────────────────────────────────
class _ActivityItem extends StatelessWidget {
  const _ActivityItem({required this.activity, required this.isDark, required this.primary});
  final Map<String, dynamic> activity;
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> typeMap = {
      'assignment': (Icons.assignment_outlined, const Color(0xFF7C3AED)),
      'session': (Icons.headset_mic_outlined, const Color(0xFF34D399)),
      'cert': (Icons.workspace_premium_outlined, const Color(0xFFD97706)),
    };
    final type = activity['type'] as String;
    final icon = (typeMap[type]?.$1 ?? Icons.circle_outlined) as IconData;
    final color = (typeMap[type]?.$2 ?? primary) as Color;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
      ),
      child: Row(
        children: [
          Container(width: 32, height: 32,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(AppRadius.sm)),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(activity['text'] as String, style: GoogleFonts.manrope(fontSize: 13,
              color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
              maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 8),
          Text(activity['time'] as String, style: GoogleFonts.manrope(fontSize: 11,
            color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Certificate card
// ─────────────────────────────────────────────────────────────────────────────
class _CertificateCard extends StatelessWidget {
  const _CertificateCard({required this.cert, required this.isDark});
  final Map<String, dynamic> cert;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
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
          Container(width: 40, height: 40,
            decoration: BoxDecoration(gradient: AppGradients.kingdomGold, borderRadius: BorderRadius.circular(AppRadius.sm)),
            child: const Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(cert['programTitle'] as String, style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600,
                  color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('${cert['verifyCode']} • ${cert['issuedAt']}',
                  style: GoogleFonts.jetBrainsMono(fontSize: 10, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.download_rounded, color: AppTheme.secondaryDark, size: 20),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty state
// ─────────────────────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.isDark, required this.primary});
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(gradient: AppGradients.royalPurple, borderRadius: BorderRadius.circular(AppRadius.xl),
                boxShadow: AppShadows.purpleGlow()),
              child: const Icon(Icons.school_rounded, size: 40, color: Colors.white),
            ),
            const SizedBox(height: 24),
            Text('Begin Your Discipleship Journey', style: GoogleFonts.fraunces(fontSize: 22, fontWeight: FontWeight.w700,
              color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
            const SizedBox(height: 8),
            Text('Connect with verified Christian mentors, join structured discipleship cohorts, and grow in faith alongside fellow believers.',
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(fontSize: 14, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
            const SizedBox(height: 24),
            ECButton(label: 'Explore Mentors & Cohorts', icon: Icons.people_rounded, onPressed: () => context.go(RouteNames.studentMentors), size: ECButtonSize.large),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
