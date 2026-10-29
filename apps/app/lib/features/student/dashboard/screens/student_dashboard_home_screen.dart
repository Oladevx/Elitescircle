import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_animated_counter.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';

/// Premium 2026 Student Dashboard — Royal Purple + Kingdom Gold.
/// Always alive: features Daily Scripture Pulse, Live Audio Fellowship rooms,
/// Enrolled Programs with 1-click Classroom entry, and Featured Cohorts discovery.
class StudentDashboardHomeScreen extends StatefulWidget {
  const StudentDashboardHomeScreen({super.key});

  @override
  State<StudentDashboardHomeScreen> createState() =>
      _StudentDashboardHomeScreenState();
}

class _StudentDashboardHomeScreenState extends State<StudentDashboardHomeScreen>
    with TickerProviderStateMixin {
  String _studentName = '';
  int _overallProgress = 0;
  int _streakDays = 1;
  bool _isLoading = true;

  late final AnimationController _staggerCtrl;
  late final List<Animation<double>> _itemFades;

  List<Map<String, dynamic>> _enrolledPrograms = [];
  List<Map<String, dynamic>> _featuredPrograms = [];
  List<Map<String, dynamic>> _certificates = [];
  List<Map<String, dynamic>> _activities = [];
  Map<String, dynamic>? _nextLiveSession;

  static const _dailyVerses = [
    (
      'Proverbs 27:17',
      'As iron sharpens iron, so one person sharpens another.',
      'True spiritual growth happens in intentional fellowship. Reach out to your cohort or join a live audio room today.'
    ),
    (
      '2 Timothy 2:2',
      'And the things you have heard me say in the presence of many witnesses entrust to reliable people who will also be qualified to teach others.',
      'Discipleship is a generational relay. What you learn in secret prayer and mentorship is meant to bless others.'
    ),
    (
      'Hebrews 10:24-25',
      'And let us consider how we may spur one another on toward love and good deeds, not giving up meeting together.',
      'Consistency in fellowship guards the heart. Take 15 minutes today to complete your next curriculum module.'
    ),
    (
      'Matthew 18:20',
      'For where two or three gather in my name, there am I with them.',
      'Whenever believers unite in voice prayer and agreement, the presence of the Kingdom is manifest.'
    ),
  ];

  @override
  void initState() {
    super.initState();
    _staggerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _itemFades = List.generate(
      6,
      (i) => Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _staggerCtrl,
          curve: Interval(i * 0.1, 0.5 + i * 0.1, curve: Curves.easeOut),
        ),
      ),
    );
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

      // 1. Load student's enrollments
      final rows = await client
          .from('enrollments')
          .select('id, program_id, progress_percent, status, enrolled_at, programs(id, title, description)')
          .eq('student_id', user.id)
          .order('enrolled_at', ascending: false);

      final activityList = <Map<String, dynamic>>[];
      final programs = (rows as List).map((r) {
        final m = Map<String, dynamic>.from(r as Map);
        final prog = (m['programs'] as Map<String, dynamic>?) ?? {};
        final pct = ((m['progress_percent'] as num?)?.toInt() ?? 0).clamp(0, 100);
        final pid = (prog['id'] ?? m['program_id'] ?? m['id']) as String;
        final title = (prog['title'] as String?) ?? 'Discipleship Cohort';
        final dt = DateTime.tryParse((m['enrolled_at'] ?? '').toString());
        activityList.add({
          'type': 'assignment',
          'text': 'Enrolled in "$title" ($pct% completed)',
          'time': dt != null ? DateFormat.MMMd().format(dt) : 'Active',
        });
        return {
          'id': pid,
          'enrollmentId': m['id'],
          'title': title,
          'mentorName': 'Verified Mentor',
          'completionPercentage': pct,
        };
      }).toList();

      // 2. Load published programs for discovery if student has few enrollments
      List<Map<String, dynamic>> featured = [];
      try {
        final pubRows = await client
            .from('programs')
            .select('id, title, description, price_cents, currency, type')
            .eq('status', 'published')
            .order('created_at', ascending: false)
            .limit(4);
        final enrolledIds = programs.map((p) => p['id'] as String).toSet();
        featured = (pubRows as List)
            .map((p) => Map<String, dynamic>.from(p as Map))
            .where((p) => !enrolledIds.contains(p['id']))
            .toList();
      } catch (_) {}

      // 3. Load upcoming or live audio session
      Map<String, dynamic>? liveSess;
      try {
        final sRows = await client
            .from('live_sessions')
            .select('*')
            .neq('status', 'ended')
            .order('created_at', ascending: false)
            .limit(1);
        if ((sRows as List).isNotEmpty) {
          liveSess = Map<String, dynamic>.from(sRows.first as Map);
        }
      } catch (_) {}

      // 4. Load certificates
      List<Map<String, dynamic>> certs = [];
      try {
        final crows = await client
            .from('certificates')
            .select('id, program_title, verify_code, issued_at')
            .eq('student_id', user.id);
        certs = (crows as List).map((r) {
          final m = Map<String, dynamic>.from(r as Map);
          return {
            'programTitle': m['program_title'] ?? 'Mentorship Cohort',
            'verifyCode': m['verify_code'] ?? m['id'] ?? '',
            'issuedAt': (m['issued_at'] as String?) ?? '',
          };
        }).toList();
        for (final c in certs) {
          activityList.add({
            'type': 'cert',
            'text': 'Earned Certificate: ${c['programTitle']}',
            'time': 'Verified',
          });
        }
      } catch (_) {}

      if (!mounted) return;
      setState(() {
        _studentName = display?.isNotEmpty == true
            ? display!
            : (user.email?.split('@').first ?? 'Disciple');
        _enrolledPrograms = programs;
        _featuredPrograms = featured;
        _nextLiveSession = liveSess;
        _certificates = certs;
        _activities = activityList;
        _overallProgress = programs.isEmpty
            ? 0
            : (programs
                        .map((p) => p['completionPercentage'] as int)
                        .reduce((a, b) => a + b) /
                    programs.length)
                .round();
        _streakDays = programs.isNotEmpty ? (1 + (_overallProgress ~/ 25)) : 1;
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
    final displayName = _studentName.isNotEmpty ? _studentName : 'Disciple';
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final verseIdx = DateTime.now().day % _dailyVerses.length;
    final dailyVerse = _dailyVerses[verseIdx];

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadDashboard,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          // ── 1. Greeting Header ───────────────────────────────────────────────
          SliverToBoxAdapter(
            child: _fadeItem(
              0,
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: AppGradients.royalPurple,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Center(
                        child: Text(
                          displayName.substring(0, 1).toUpperCase(),
                          style: GoogleFonts.fraunces(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Grace & Peace 👋',
                            style: GoogleFonts.manrope(
                              fontSize: 12,
                              color: isDark
                                  ? AppTheme.onSurfaceDark
                                  : AppTheme.onSurfaceLight,
                            ),
                          ),
                          Text(
                            displayName,
                            style: GoogleFonts.fraunces(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                              color: isDark
                                  ? AppTheme.onBackgroundDark
                                  : AppTheme.onBackgroundLight,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppGradients.electricPurple,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        boxShadow: AppShadows.purpleGlow(opacity: 0.25),
                      ),
                      child: Text(
                        '$_overallProgress% Done',
                        style: GoogleFonts.manrope(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── 2. Daily Kingdom Word & Spiritual Pulse Card ─────────────────────
          SliverToBoxAdapter(
            child: _fadeItem(
              1,
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFB45309)
                            .withValues(alpha: isDark ? 0.22 : 0.08),
                        const Color(0xFF7C3AED)
                            .withValues(alpha: isDark ? 0.18 : 0.06),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(
                      color: const Color(0xFFD97706).withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            size: 16,
                            color: Color(0xFFD97706),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'DAILY KINGDOM WORD • ${dailyVerse.$1.toUpperCase()}',
                            style: GoogleFonts.manrope(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: const Color(0xFFD97706),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '"${dailyVerse.$2}"',
                        style: GoogleFonts.fraunces(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          fontStyle: FontStyle.italic,
                          color: isDark
                              ? AppTheme.onBackgroundDark
                              : AppTheme.onBackgroundLight,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        dailyVerse.$3,
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          height: 1.4,
                          color: isDark
                              ? AppTheme.onSurfaceDark
                              : AppTheme.onSurfaceLight,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ECButton(
                            label: 'Pray in Agreement',
                            icon: Icons.volunteer_activism_rounded,
                            size: ECButtonSize.small,
                            variant: ECButtonVariant.gold,
                            onPressed: () =>
                                context.go(RouteNames.studentPrayerRoom),
                          ),
                          ECButton(
                            label: 'Community Fellowship',
                            icon: Icons.forum_outlined,
                            size: ECButtonSize.small,
                            variant: ECButtonVariant.secondary,
                            onPressed: () =>
                                context.go('/student/community/global'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── 3. KPI Metric Cards ──────────────────────────────────────────────
          SliverToBoxAdapter(
            child: _fadeItem(
              1,
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: _KpiRow(
                  isDark: isDark,
                  primary: primary,
                  enrolledCount: _enrolledPrograms.length,
                  lessonCount: _enrolledPrograms.length * 4,
                  streakDays: _streakDays,
                  certCount: _certificates.length,
                ),
              ),
            ),
          ),

          // ── 4. Live Audio Fellowship Banner ──────────────────────────────────
          SliverToBoxAdapter(
            child: _fadeItem(
              2,
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: _LiveSessionBanner(
                  isDark: isDark,
                  primary: primary,
                  session: _nextLiveSession,
                ),
              ),
            ),
          ),

          // ── 5. Enrolled Programs Section ─────────────────────────────────────
          SliverToBoxAdapter(
            child: _fadeItem(
              3,
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'My Enrolled Cohorts',
                      style: GoogleFonts.fraunces(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppTheme.onBackgroundDark
                            : AppTheme.onBackgroundLight,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go(RouteNames.studentMentors),
                      style: TextButton.styleFrom(
                        foregroundColor: primary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        textStyle: GoogleFonts.manrope(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: const Text('Explore Mentors →'),
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (_enrolledPrograms.isEmpty)
            SliverToBoxAdapter(
              child: _fadeItem(
                3,
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color:
                          isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                        color: isDark
                            ? AppTheme.dividerDark
                            : AppTheme.dividerLight,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                gradient: AppGradients.royalPurple,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                              ),
                              child: const Icon(
                                Icons.school_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Start Your First Discipleship Cohort',
                                    style: GoogleFonts.fraunces(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? AppTheme.onBackgroundDark
                                          : AppTheme.onBackgroundLight,
                                    ),
                                  ),
                                  Text(
                                    'Join a mentor-led cohort or try the interactive Biblical Leadership Foundations classroom right now.',
                                    style: GoogleFonts.manrope(
                                      fontSize: 12,
                                      color: isDark
                                          ? AppTheme.onSurfaceDark
                                          : AppTheme.onSurfaceLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            ECButton(
                              label: 'Browse Cohorts',
                              icon: Icons.people_rounded,
                              size: ECButtonSize.small,
                              onPressed: () =>
                                  context.go(RouteNames.studentMentors),
                            ),
                            ECButton(
                              label: 'Open Sample Classroom',
                              icon: Icons.play_lesson_rounded,
                              variant: ECButtonVariant.secondary,
                              size: ECButtonSize.small,
                              onPressed: () =>
                                  context.go('/student/learning/les-101'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => _fadeItem(
                  4,
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: _ProgramCard(
                      program: _enrolledPrograms[i],
                      isDark: isDark,
                      primary: primary,
                      onTap: () => context.go(
                        '/student/learning/${_enrolledPrograms[i]['id']}',
                      ),
                    ),
                  ),
                ),
                childCount: _enrolledPrograms.length,
              ),
            ),

          // ── 6. Featured Published Cohorts (if available) ─────────────────────
          if (_featuredPrograms.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: _fadeItem(
                4,
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Text(
                    'Open Cohorts Accepting Disciples',
                    style: GoogleFonts.fraunces(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppTheme.onBackgroundDark
                          : AppTheme.onBackgroundLight,
                    ),
                  ),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final fp = _featuredPrograms[i];
                  final cents = (fp['price_cents'] as num?)?.toInt() ?? 0;
                  return _fadeItem(
                    4,
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.surfaceDark
                              : AppTheme.surfaceLight,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(
                            color: isDark
                                ? AppTheme.dividerDark
                                : AppTheme.dividerLight,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: primary.withValues(alpha: 0.12),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.sm),
                              ),
                              child: Icon(
                                Icons.menu_book_rounded,
                                color: primary,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    (fp['title'] as String?) ?? 'Program',
                                    style: GoogleFonts.manrope(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? AppTheme.onBackgroundDark
                                          : AppTheme.onBackgroundLight,
                                    ),
                                  ),
                                  Text(
                                    cents == 0
                                        ? 'FREE ENROLLMENT • Open Cohort'
                                        : 'Open Cohort',
                                    style: GoogleFonts.manrope(
                                      fontSize: 11,
                                      color: const Color(0xFF10B981),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ECButton(
                              label: 'View',
                              size: ECButtonSize.small,
                              onPressed: () =>
                                  context.go(RouteNames.studentMentors),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                childCount: _featuredPrograms.length,
              ),
            ),
          ],

          // ── 7. Recent Activity ───────────────────────────────────────────────
          if (_activities.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: _fadeItem(
                4,
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Text(
                    'Recent Activity',
                    style: GoogleFonts.fraunces(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppTheme.onBackgroundDark
                          : AppTheme.onBackgroundLight,
                    ),
                  ),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => _fadeItem(
                  5,
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: _ActivityItem(
                      activity: _activities[i],
                      isDark: isDark,
                      primary: primary,
                    ),
                  ),
                ),
                childCount: _activities.length,
              ),
            ),
          ],

          // ── 8. Certificates Section ──────────────────────────────────────────
          if (_certificates.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: _fadeItem(
                5,
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.workspace_premium_rounded,
                        color: AppTheme.secondaryDark,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Verified Certificates',
                        style: GoogleFonts.fraunces(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppTheme.onBackgroundDark
                              : AppTheme.onBackgroundLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => _fadeItem(
                  5,
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: _CertificateCard(
                      cert: _certificates[i],
                      isDark: isDark,
                      onTap: () => context.go(
                        '/verify-certificate/${_certificates[i]['verifyCode']}',
                      ),
                    ),
                  ),
                ),
                childCount: _certificates.length,
              ),
            ),
          ],

          SliverToBoxAdapter(child: SizedBox(height: 80 + bottomPad)),
        ],
      ),
    );
  }
}

class _KpiRow extends StatelessWidget {
  const _KpiRow({
    required this.isDark,
    required this.primary,
    required this.enrolledCount,
    this.lessonCount = 0,
    this.streakDays = 1,
    this.certCount = 0,
  });
  final bool isDark;
  final Color primary;
  final int enrolledCount;
  final int lessonCount;
  final int streakDays;
  final int certCount;

  @override
  Widget build(BuildContext context) {
    final items = [
      (enrolledCount, 'Cohorts', Icons.school_outlined, primary),
      (
        lessonCount,
        'Modules',
        Icons.play_lesson_outlined,
        const Color(0xFF34D399)
      ),
      (
        streakDays,
        'Day Streak',
        Icons.local_fire_department_outlined,
        const Color(0xFFD97706)
      ),
      (
        certCount,
        'Certificates',
        Icons.workspace_premium_outlined,
        const Color(0xFFB45309)
      ),
    ];

    return LayoutBuilder(
      builder: (_, constraints) {
        final itemW = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: items
              .map(
                (item) => SizedBox(
                  width: itemW,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color:
                          isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                        color: isDark
                            ? AppTheme.dividerDark
                            : AppTheme.dividerLight,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: item.$4.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Icon(item.$3, size: 16, color: item.$4),
                        ),
                        const SizedBox(height: 10),
                        ECAnimatedCounter(
                          value: item.$1,
                          style: GoogleFonts.fraunces(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            color: isDark
                                ? AppTheme.onBackgroundDark
                                : AppTheme.onBackgroundLight,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.$2,
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            color: isDark
                                ? AppTheme.onSurfaceDark
                                : AppTheme.onSurfaceLight,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _LiveSessionBanner extends StatelessWidget {
  const _LiveSessionBanner({
    required this.isDark,
    required this.primary,
    this.session,
  });
  final bool isDark;
  final Color primary;
  final Map<String, dynamic>? session;

  @override
  Widget build(BuildContext context) {
    final title =
        (session?['title'] as String?) ?? 'Live Audio Fellowship & Prayer Room';
    final roomName =
        (session?['room_name'] as String?) ?? 'Voice Fellowship Stage • Open Now';
    final isLive = session != null;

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
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF34D399).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(
              Icons.headset_mic_rounded,
              color: Color(0xFF34D399),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isLive
                            ? const Color(0xFFDC2626)
                            : const Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isLive ? 'LIVE AUDIO ROOM' : 'VOICE FELLOWSHIP',
                            style: GoogleFonts.manrope(
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: GoogleFonts.fraunces(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppTheme.onBackgroundDark
                        : AppTheme.onBackgroundLight,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  roomName,
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    color:
                        isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ECButton(
            label: 'Join Audio',
            icon: Icons.mic_rounded,
            size: ECButtonSize.small,
            onPressed: () => context.go(RouteNames.studentLiveSessions),
          ),
        ],
      ),
    );
  }
}

class _ProgramCard extends StatelessWidget {
  const _ProgramCard({
    required this.program,
    required this.isDark,
    required this.primary,
    required this.onTap,
  });
  final Map<String, dynamic> program;
  final bool isDark;
  final Color primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pct = program['completionPercentage'] as int;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(Icons.menu_book_rounded, size: 18, color: primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        program['title'] as String,
                        style: GoogleFonts.manrope(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppTheme.onBackgroundDark
                              : AppTheme.onBackgroundLight,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Tap to enter classroom & mark modules complete →',
                        style: GoogleFonts.manrope(
                          fontSize: 11,
                          color: primary,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$pct%',
                  style: GoogleFonts.fraunces(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: primary,
                  ),
                ),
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
                  backgroundColor:
                      primary.withValues(alpha: isDark ? 0.15 : 0.1),
                  minHeight: 5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityItem extends StatelessWidget {
  const _ActivityItem({
    required this.activity,
    required this.isDark,
    required this.primary,
  });
  final Map<String, dynamic> activity;
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    final Map<String, (IconData, Color)> typeMap = {
      'assignment': (Icons.assignment_outlined, const Color(0xFF7C3AED)),
      'session': (Icons.headset_mic_outlined, const Color(0xFF34D399)),
      'cert': (Icons.workspace_premium_outlined, const Color(0xFFD97706)),
    };
    final type = activity['type'] as String;
    final icon = typeMap[type]?.$1 ?? Icons.circle_outlined;
    final color = typeMap[type]?.$2 ?? primary;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              activity['text'] as String,
              style: GoogleFonts.manrope(
                fontSize: 13,
                color: isDark
                    ? AppTheme.onBackgroundDark
                    : AppTheme.onBackgroundLight,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            activity['time'] as String,
            style: GoogleFonts.manrope(
              fontSize: 11,
              color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _CertificateCard extends StatelessWidget {
  const _CertificateCard({
    required this.cert,
    required this.isDark,
    required this.onTap,
  });
  final Map<String, dynamic> cert;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFFB45309).withValues(alpha: isDark ? 0.15 : 0.06),
              const Color(0xFFD97706).withValues(alpha: isDark ? 0.08 : 0.03),
            ],
          ),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: const Color(0xFFD97706).withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: AppGradients.kingdomGold,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: const Icon(
                Icons.workspace_premium_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cert['programTitle'] as String,
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppTheme.onBackgroundDark
                          : AppTheme.onBackgroundLight,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Tap to view verifiable diploma • ${cert['verifyCode']}',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 10,
                      color: isDark
                          ? AppTheme.onSurfaceDark
                          : AppTheme.onSurfaceLight,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.open_in_new_rounded,
              color: AppTheme.secondaryDark,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
