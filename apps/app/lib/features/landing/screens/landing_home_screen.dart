import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';

/// Public landing page for ElitesCircle — Christian discipleship & mentorship.
class LandingHomeScreen extends StatefulWidget {
  const LandingHomeScreen({super.key});

  @override
  State<LandingHomeScreen> createState() => _LandingHomeScreenState();
}

class _LandingHomeScreenState extends State<LandingHomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _visionKey = GlobalKey();
  final GlobalKey _howItWorksKey = GlobalKey();
  final GlobalKey _pricingKey = GlobalKey();
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.offset > 40 && !_isScrolled) {
        setState(() => _isScrolled = true);
      } else if (_scrollController.offset <= 40 && _isScrolled) {
        setState(() => _isScrolled = false);
      }
    });
  }

  void _scrollTo(GlobalKey key) {
    final targetContext = key.currentContext;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 900;
    final isMobile = screenWidth < 600;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF07060D) : const Color(0xFFFAF9FF),
      extendBodyBehindAppBar: true,
      appBar: _LandingTopNav(
        isScrolled: _isScrolled,
        isDark: isDark,
        primary: primary,
        isMobile: isMobile,
        onVisionTap: () => _scrollTo(_visionKey),
        onHowItWorksTap: () => _scrollTo(_howItWorksKey),
        onPricingTap: () => _scrollTo(_pricingKey),
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            SizedBox(height: isMobile ? 80 : 100),

            // ── 1. HERO ─────────────────────────────────────────────────────
            _LandingHeroSection(
                isDark: isDark,
                primary: primary,
                isDesktop: isDesktop,
                isMobile: isMobile),

            const SizedBox(height: 56),

            // ── 2. VISION ───────────────────────────────────────────────────
            Container(
              key: _visionKey,
              child: _LandingVisionSection(
                  isDark: isDark, primary: primary, isDesktop: isDesktop),
            ),

            const SizedBox(height: 64),

            // ── 3. HOW IT WORKS ─────────────────────────────────────────────
            Container(
              key: _howItWorksKey,
              child: _HowItWorksSection(
                  isDark: isDark, primary: primary, isDesktop: isDesktop),
            ),

            const SizedBox(height: 64),

            // ── 4. PRICING ──────────────────────────────────────────────────
            Container(
              key: _pricingKey,
              child: _LandingPricingSection(
                  isDark: isDark, primary: primary, isDesktop: isDesktop),
            ),

            const SizedBox(height: 64),

            // ── 5. FAQ ──────────────────────────────────────────────────────
            _LandingFaqSection(isDark: isDark, primary: primary),

            const SizedBox(height: 64),

            // ── FOOTER ──────────────────────────────────────────────────────
            _LandingFooter(
                isDark: isDark, primary: primary, isMobile: isMobile),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Top Navigation Bar
// ─────────────────────────────────────────────────────────────────────────────
class _LandingTopNav extends StatelessWidget implements PreferredSizeWidget {
  const _LandingTopNav({
    required this.isScrolled,
    required this.isDark,
    required this.primary,
    required this.isMobile,
    this.onVisionTap,
    this.onHowItWorksTap,
    this.onPricingTap,
  });
  final bool isScrolled;
  final bool isDark;
  final Color primary;
  final bool isMobile;
  final VoidCallback? onVisionTap;
  final VoidCallback? onHowItWorksTap;
  final VoidCallback? onPricingTap;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  void _showMobileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF120E22) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset('assets/images/logo.png',
                      width: 32, height: 32, fit: BoxFit.cover),
                ),
                const SizedBox(width: 10),
                Text('ElitesCircle',
                    style: GoogleFonts.fraunces(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? AppTheme.onBackgroundDark
                            : AppTheme.onBackgroundLight)),
                const Spacer(),
                IconButton(
                  icon: Icon(Icons.close_rounded,
                      color: isDark
                          ? AppTheme.onBackgroundDark
                          : AppTheme.onBackgroundLight),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Icon(Icons.volunteer_activism_outlined, color: primary),
              title: Text('How It Works',
                  style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppTheme.onBackgroundDark
                          : AppTheme.onBackgroundLight)),
              onTap: () {
                Navigator.pop(context);
                if (onHowItWorksTap != null) {
                  onHowItWorksTap!();
                } else {
                  context.push('/landing/about');
                }
              },
            ),
            ListTile(
              leading: Icon(Icons.workspace_premium_outlined, color: primary),
              title: Text('Mentor Plans',
                  style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppTheme.onBackgroundDark
                          : AppTheme.onBackgroundLight)),
              onTap: () {
                Navigator.pop(context);
                if (onPricingTap != null) {
                  onPricingTap!();
                } else {
                  context.push('/landing/pricing');
                }
              },
            ),
            ListTile(
              leading: Icon(Icons.info_outline_rounded, color: primary),
              title: Text('About Our Vision',
                  style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppTheme.onBackgroundDark
                          : AppTheme.onBackgroundLight)),
              onTap: () {
                Navigator.pop(context);
                if (onVisionTap != null) {
                  onVisionTap!();
                } else {
                  context.push('/landing/about');
                }
              },
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: ECButton(
                    label: 'Sign In',
                    variant: ECButtonVariant.ghost,
                    onPressed: () {
                      Navigator.pop(context);
                      context.go(RouteNames.login);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ECButton(
                    label: 'Get Started',
                    onPressed: () {
                      Navigator.pop(context);
                      context.go(RouteNames.signup);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
            sigmaX: isScrolled ? 20 : 0, sigmaY: isScrolled ? 20 : 0),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 64 + topPad,
          padding: EdgeInsets.only(
              top: topPad, left: isMobile ? 12 : 24, right: isMobile ? 12 : 24),
          decoration: BoxDecoration(
            color: isScrolled
                ? (isDark
                    ? const Color(0xFF07060D).withValues(alpha: 0.9)
                    : Colors.white.withValues(alpha: 0.9))
                : Colors.transparent,
            border: isScrolled
                ? Border(
                    bottom: BorderSide(
                        color: isDark
                            ? AppTheme.dividerDark
                            : AppTheme.dividerLight,
                        width: 0.5))
                : null,
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset('assets/images/logo.png',
                    width: 28, height: 28, fit: BoxFit.cover),
              ),
              const SizedBox(width: 8),
              Text(
                'ElitesCircle',
                style: GoogleFonts.fraunces(
                  fontSize: isMobile ? 16 : 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: isDark
                      ? AppTheme.onBackgroundDark
                      : AppTheme.onBackgroundLight,
                ),
              ),
              const Spacer(),
              if (!isMobile) ...[
                _NavTextButton(
                    label: 'Our Vision',
                    onTap: onVisionTap ?? () => context.push('/landing/about')),
                _NavTextButton(
                    label: 'How It Works',
                    onTap: onHowItWorksTap ?? () => context.push('/landing/about')),
                _NavTextButton(
                    label: 'Mentor Plans',
                    onTap: onPricingTap ?? () => context.push('/landing/pricing')),
                const SizedBox(width: 16),
                ECButton(
                  label: 'Sign In',
                  variant: ECButtonVariant.ghost,
                  size: ECButtonSize.small,
                  onPressed: () => context.go(RouteNames.login),
                ),
                const SizedBox(width: 8),
                ECButton(
                  label: 'Get Started',
                  size: ECButtonSize.small,
                  onPressed: () => context.go(RouteNames.signup),
                ),
              ] else ...[
                ECButton(
                  label: 'Get Started',
                  size: ECButtonSize.small,
                  onPressed: () => context.go(RouteNames.signup),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: Icon(Icons.menu_rounded,
                      color: isDark
                          ? AppTheme.onBackgroundDark
                          : AppTheme.onBackgroundLight),
                  onPressed: () => _showMobileMenu(context),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTextButton extends StatelessWidget {
  const _NavTextButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextButton(
      onPressed: onTap,
      child: Text(label,
          style: GoogleFonts.manrope(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isDark
                  ? AppTheme.onBackgroundDark.withValues(alpha: 0.8)
                  : AppTheme.onBackgroundLight.withValues(alpha: 0.8))),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 1. Hero Section
// ─────────────────────────────────────────────────────────────────────────────
class _LandingHeroSection extends StatelessWidget {
  const _LandingHeroSection(
      {required this.isDark,
      required this.primary,
      required this.isDesktop,
      required this.isMobile});
  final bool isDark;
  final Color primary;
  final bool isDesktop;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              // Badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: isDark ? 0.18 : 0.08),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(color: primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                            color: primary, shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Text('CHRISTIAN MENTORSHIP & DISCIPLESHIP PLATFORM',
                        style: GoogleFonts.manrope(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: primary,
                            letterSpacing: 0.8)),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Title
              Text(
                'Equip Disciples. Build Cohorts.\nMultiply Your Ministry Impact.',
                textAlign: TextAlign.center,
                style: GoogleFonts.fraunces(
                  fontSize: isMobile ? 30 : (isDesktop ? 52 : 40),
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.5,
                  height: 1.1,
                  color: isDark
                      ? AppTheme.onBackgroundDark
                      : AppTheme.onBackgroundLight,
                ),
              ),

              const SizedBox(height: 16),

              // Subtitle
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 740),
                child: Text(
                  'A sacred, structured sanctuary for verified Christian mentors, pastors, and teachers to host transformational cohorts, lead live fellowships, and walk closely with disciples in faith and calling.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.manrope(
                    fontSize: isMobile ? 15 : 18,
                    height: 1.6,
                    color: isDark
                        ? AppTheme.onSurfaceDark
                        : AppTheme.onSurfaceLight,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Hero CTAs
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 14,
                runSpacing: 12,
                children: [
                  ECButton(
                    label: 'Join as a Disciple',
                    icon: Icons.arrow_forward_rounded,
                    size: ECButtonSize.large,
                    onPressed: () => context.go(RouteNames.signup),
                  ),
                  ECButton(
                    label: 'Become a Mentor',
                    icon: Icons.workspace_premium_rounded,
                    variant: ECButtonVariant.gold,
                    size: ECButtonSize.large,
                    onPressed: () => context.go(RouteNames.signup),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 2. Vision Section
// ─────────────────────────────────────────────────────────────────────────────
class _LandingVisionSection extends StatelessWidget {
  const _LandingVisionSection(
      {required this.isDark, required this.primary, required this.isDesktop});
  final bool isDark;
  final Color primary;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  gradient: isDark
                      ? AppGradients.darkGlass
                      : AppGradients.subtleSurface,
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  border: Border.all(
                      color: isDark
                          ? AppTheme.dividerDark
                          : AppTheme.dividerLight),
                ),
                child: Column(
                  children: [
                    Icon(Icons.volunteer_activism_rounded,
                        size: 40, color: primary),
                    const SizedBox(height: 16),
                    Text(
                      'OUR KINGDOM VISION',
                      style: GoogleFonts.manrope(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: primary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Equipping the Saints for Spiritual Maturity',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.fraunces(
                          fontSize: isDesktop ? 30 : 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                          color: isDark
                              ? AppTheme.onBackgroundDark
                              : AppTheme.onBackgroundLight),
                    ),
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 740),
                      child: Text(
                        'True discipleship is relational, structured, and rooted in the Word. ElitesCircle brings your teachings, live meetings, assignments, and prayer requests into one focused sanctuary — empowering mentors to equip faithful leaders who will equip others (2 Timothy 2:2).',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.manrope(
                            fontSize: 15,
                            height: 1.6,
                            color: isDark
                                ? AppTheme.onSurfaceDark
                                : AppTheme.onSurfaceLight),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 3. How It Works Section
// ─────────────────────────────────────────────────────────────────────────────
class _HowItWorksSection extends StatelessWidget {
  const _HowItWorksSection(
      {required this.isDark, required this.primary, required this.isDesktop});
  final bool isDark;
  final Color primary;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final studentSteps = [
      (
        Icons.search_rounded,
        'Find a Verified Mentor',
        'Browse vetted pastors, teachers, and marketplace Christian leaders with verified ministry fruit.'
      ),
      (
        Icons.groups_rounded,
        'Join a Transformative Cohort',
        'Learn in structured 4-to-12 week cohorts with weekly live sessions, biblical curriculum, and assignments.'
      ),
      (
        Icons.favorite_rounded,
        'Grow in Fellowship & Prayer',
        'Submit prayer requests, receive pastoral guidance, and build lifelong kingdom relationships with fellow disciples.'
      ),
    ];

    final mentorSteps = [
      (
        Icons.menu_book_rounded,
        'Launch Your Cohort',
        'Define your discipleship syllabus, live meeting schedule, and curriculum in minutes.'
      ),
      (
        Icons.people_alt_rounded,
        'Gather & Disciple Believers',
        'Invite serious believers into an intimate, structured learning community that you shepherd.'
      ),
      (
        Icons.verified_rounded,
        'Sustainable Ministry Steward',
        'Offer free access or set paid enrollment with seamless, automated dual-currency payouts (NGN & USD).'
      ),
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Text('How It Works',
                  style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: primary)),
              const SizedBox(height: 8),
              Text('One platform, two callings — both built on discipleship.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.fraunces(
                      fontSize: isDesktop ? 30 : 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: isDark
                          ? AppTheme.onBackgroundDark
                          : AppTheme.onBackgroundLight)),
              const SizedBox(height: 36),
              LayoutBuilder(
                builder: (context, constraints) {
                  return isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                                child: _HowItWorksCard(
                                    title: 'For Students',
                                    subtitle: 'Free to join and learn',
                                    steps: studentSteps,
                                    isDark: isDark,
                                    primary: primary)),
                            const SizedBox(width: 24),
                            Expanded(
                                child: _HowItWorksCard(
                                    title: 'For Mentors',
                                    subtitle: 'Build a school of discipleship',
                                    steps: mentorSteps,
                                    isDark: isDark,
                                    primary: primary)),
                          ],
                        )
                      : Column(
                          children: [
                            _HowItWorksCard(
                                title: 'For Students',
                                subtitle: 'Free to join and learn',
                                steps: studentSteps,
                                isDark: isDark,
                                primary: primary),
                            const SizedBox(height: 20),
                            _HowItWorksCard(
                                title: 'For Mentors',
                                subtitle: 'Build a school of discipleship',
                                steps: mentorSteps,
                                isDark: isDark,
                                primary: primary),
                          ],
                        );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HowItWorksCard extends StatelessWidget {
  const _HowItWorksCard(
      {required this.title,
      required this.subtitle,
      required this.steps,
      required this.isDark,
      required this.primary});
  final String title;
  final String subtitle;
  final List<(IconData, String, String)> steps;
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
            color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: GoogleFonts.fraunces(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: isDark
                      ? AppTheme.onBackgroundDark
                      : AppTheme.onBackgroundLight)),
          const SizedBox(height: 4),
          Text(subtitle,
              style: GoogleFonts.manrope(fontSize: 13, color: primary)),
          const SizedBox(height: 24),
          ...List.generate(steps.length, (i) {
            final step = steps[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: isDark ? 0.18 : 0.08),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(step.$1, size: 22, color: primary),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${i + 1}. ${step.$2}',
                            style: GoogleFonts.manrope(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppTheme.onBackgroundDark
                                    : AppTheme.onBackgroundLight)),
                        const SizedBox(height: 4),
                        Text(step.$3,
                            style: GoogleFonts.manrope(
                                fontSize: 13,
                                height: 1.5,
                                color: isDark
                                    ? AppTheme.onSurfaceDark
                                    : AppTheme.onSurfaceLight)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 4. Pricing Section
// ─────────────────────────────────────────────────────────────────────────────
class _LandingPricingSection extends StatelessWidget {
  const _LandingPricingSection(
      {required this.isDark, required this.primary, required this.isDesktop});
  final bool isDark;
  final Color primary;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Text('MENTOR PLANS',
                  style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: primary,
                      letterSpacing: 1.2)),
              const SizedBox(height: 8),
              Text('Disciples Learn Free. Mentors Grow With the Right Plan.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.fraunces(
                      fontSize: isDesktop ? 34 : 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                      color: isDark
                          ? AppTheme.onBackgroundDark
                          : AppTheme.onBackgroundLight)),
              const SizedBox(height: 12),
              Text(
                  'Students join and access free cohorts at zero platform cost. Mentors choose a subscription tier to launch cohorts, host live sessions, and steward disciples.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.manrope(
                      fontSize: 14,
                      height: 1.5,
                      color: isDark
                          ? AppTheme.onSurfaceDark
                          : AppTheme.onSurfaceLight)),
              const SizedBox(height: 36),
              LayoutBuilder(
                builder: (context, constraints) {
                  return isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                                child: _PricingTierCard(
                                    title: 'Seed Mentor',
                                    price: 'Free',
                                    period: '',
                                    desc:
                                        'Start discipling at zero cost. Public profile, 1 active cohort, live rooms, and prayer wall.',
                                    features: const [
                                      'Verified mentor profile',
                                      '1 active cohort (up to 15 disciples)',
                                      'Host HD live sessions',
                                      'Prayer wall & community',
                                      'Direct student enrollment'
                                    ],
                                    isPopular: false,
                                    isDark: isDark,
                                    primary: primary)),
                            const SizedBox(width: 12),
                            Expanded(
                                child: _PricingTierCard(
                                    title: 'Kingdom Builder',
                                    price: '\$9',
                                    period: '/month',
                                    desc:
                                        'For active pastors and ministry teachers building multiple discipleship cohorts.',
                                    features: const [
                                      'Everything in Seed',
                                      'Up to 5 active cohorts',
                                      'Unlimited enrolled disciples',
                                      'Session recording archives',
                                      'Priority verification review'
                                    ],
                                    isPopular: true,
                                    isDark: isDark,
                                    primary: primary)),
                            const SizedBox(width: 12),
                            Expanded(
                                child: _PricingTierCard(
                                    title: 'Ministry Leader',
                                    price: '\$19',
                                    period: '/month',
                                    desc:
                                        'For churches, ministries, and networks running multiple tracks and leaders.',
                                    features: const [
                                      'Everything in Kingdom Builder',
                                      'Unlimited active cohorts',
                                      'Multi-leader team access',
                                      'Custom discipleship certificates',
                                      'Dedicated priority support'
                                    ],
                                    isPopular: false,
                                    isDark: isDark,
                                    primary: primary)),
                          ],
                        )
                      : Column(
                          children: [
                            _PricingTierCard(
                                title: 'Seed Mentor',
                                price: 'Free',
                                period: '',
                                desc:
                                    'Start discipling at zero cost. Public profile, 1 active cohort, live rooms, and prayer wall.',
                                features: const [
                                  'Verified mentor profile',
                                  '1 active cohort (up to 15 disciples)',
                                  'Host HD live sessions',
                                  'Prayer wall & community',
                                  'Direct student enrollment'
                                ],
                                isPopular: false,
                                isDark: isDark,
                                primary: primary),
                            const SizedBox(height: 16),
                            _PricingTierCard(
                                title: 'Kingdom Builder',
                                price: '\$9',
                                period: '/month',
                                desc:
                                    'For active pastors and ministry teachers building multiple discipleship cohorts.',
                                features: const [
                                  'Everything in Seed',
                                  'Up to 5 active cohorts',
                                  'Unlimited enrolled disciples',
                                  'Session recording archives',
                                  'Priority verification review'
                                ],
                                isPopular: true,
                                isDark: isDark,
                                primary: primary),
                            const SizedBox(height: 16),
                            _PricingTierCard(
                                title: 'Ministry Leader',
                                price: '\$19',
                                period: '/month',
                                desc:
                                    'For churches, ministries, and networks running multiple tracks and leaders.',
                                features: const [
                                  'Everything in Kingdom Builder',
                                  'Unlimited active cohorts',
                                  'Multi-leader team access',
                                  'Custom discipleship certificates',
                                  'Dedicated priority support'
                                ],
                                isPopular: false,
                                isDark: isDark,
                                primary: primary),
                          ],
                        );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PricingTierCard extends StatelessWidget {
  const _PricingTierCard(
      {required this.title,
      required this.price,
      required this.period,
      required this.desc,
      required this.features,
      required this.isPopular,
      required this.isDark,
      required this.primary});
  final String title;
  final String price;
  final String period;
  final String desc;
  final List<String> features;
  final bool isPopular;
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isPopular
            ? primary.withValues(alpha: isDark ? 0.16 : 0.06)
            : (isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
            color: isPopular
                ? primary
                : (isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
            width: isPopular ? 2 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isPopular)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                  gradient: AppGradients.kingdomGold,
                  borderRadius: BorderRadius.circular(4)),
              child: Text('RECOMMENDED TIER',
                  style: GoogleFonts.manrope(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: Colors.white)),
            ),
          Text(title,
              style: GoogleFonts.fraunces(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: isDark
                      ? AppTheme.onBackgroundDark
                      : AppTheme.onBackgroundLight)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(price,
                  style: GoogleFonts.fraunces(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? AppTheme.onBackgroundDark
                          : AppTheme.onBackgroundLight)),
              Text(period,
                  style: GoogleFonts.manrope(
                      fontSize: 13,
                      color: isDark
                          ? AppTheme.onSurfaceDark
                          : AppTheme.onSurfaceLight)),
            ],
          ),
          const SizedBox(height: 8),
          Text(desc,
              style: GoogleFonts.manrope(
                  fontSize: 12,
                  height: 1.4,
                  color: isDark
                      ? AppTheme.onSurfaceDark
                      : AppTheme.onSurfaceLight)),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          ...features.map((f) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_rounded, size: 16, color: primary),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(f,
                            style: GoogleFonts.manrope(
                                fontSize: 12,
                                color: isDark
                                    ? AppTheme.onBackgroundDark
                                    : AppTheme.onBackgroundLight))),
                  ],
                ),
              )),
          const SizedBox(height: 20),
          ECButton(
            label: 'Get Started',
            fullWidth: true,
            variant:
                isPopular ? ECButtonVariant.primary : ECButtonVariant.secondary,
            onPressed: () => context.go(RouteNames.signup),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline_rounded,
                  size: 12, color: isDark ? Colors.white54 : Colors.black45),
              const SizedBox(width: 4),
              Text(
                'Secure payments',
                style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white54 : Colors.black45),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 5. FAQ Section
// ─────────────────────────────────────────────────────────────────────────────
class _LandingFaqSection extends StatelessWidget {
  const _LandingFaqSection({required this.isDark, required this.primary});
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    final faqs = [
      (
        'How are mentors verified on ElitesCircle?',
        'Every mentor undergoes a multi-stage verification validating their credentials, ministry experience, and character references before they can teach or mentor.'
      ),
      (
        'How much does it cost to join as a student?',
        'Joining as a student is completely free. You only pay when you enroll in a paid program, cohort, or 1-on-1 consultation that a mentor has chosen to charge for.'
      ),
      (
        'How do mentors earn?',
        'Mentors set their own prices for programs and sessions. The platform takes a transparent 10% fee on paid enrollments and provides the tools to manage everything.'
      ),
      (
        'Can I participate in live sessions on mobile devices?',
        'Yes, ElitesCircle works on Web, iOS, and Android with built-in HD live meeting capabilities.'
      ),
      (
        'How does payment billing work?',
        'Payments are processed securely through our regional payment partners — Paystack (Card, Bank Transfer, USSD, Mobile Money) or Stripe — depending on your country.'
      ),
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Text('Frequently Asked Questions',
                  style: GoogleFonts.fraunces(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? AppTheme.onBackgroundDark
                          : AppTheme.onBackgroundLight)),
              const SizedBox(height: 24),
              ...faqs.map((faq) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color:
                          isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                          color: isDark
                              ? AppTheme.dividerDark
                              : AppTheme.dividerLight),
                    ),
                    child: ExpansionTile(
                      title: Text(faq.$1,
                          style: GoogleFonts.manrope(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppTheme.onBackgroundDark
                                  : AppTheme.onBackgroundLight)),
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: Text(faq.$2,
                              style: GoogleFonts.manrope(
                                  fontSize: 13,
                                  height: 1.5,
                                  color: isDark
                                      ? AppTheme.onSurfaceDark
                                      : AppTheme.onSurfaceLight)),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Footer
// ─────────────────────────────────────────────────────────────────────────────
class _LandingFooter extends StatelessWidget {
  const _LandingFooter(
      {required this.isDark, required this.primary, required this.isMobile});
  final bool isDark;
  final Color primary;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF07060D) : const Color(0xFFFAF9FF),
        border: Border(
            top: BorderSide(
                color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.asset('assets/images/logo.png',
                            width: 24, height: 24, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 8),
                      Text('ElitesCircle',
                          style: GoogleFonts.fraunces(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppTheme.onBackgroundDark
                                  : AppTheme.onBackgroundLight)),
                    ],
                  ),
                  Text('© 2026 ElitesCircle Platform. All rights reserved.',
                      style: GoogleFonts.manrope(
                          fontSize: 11,
                          color: isDark
                              ? AppTheme.onSurfaceDark
                              : AppTheme.onSurfaceLight)),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => context.push(RouteNames.terms),
                    child: Text('Terms of Service',
                        style: GoogleFonts.manrope(
                            fontSize: 12,
                            color: isDark
                                ? AppTheme.onSurfaceDark
                                : AppTheme.onSurfaceLight)),
                  ),
                  TextButton(
                    onPressed: () => context.push(RouteNames.privacy),
                    child: Text('Privacy Policy',
                        style: GoogleFonts.manrope(
                            fontSize: 12,
                            color: isDark
                                ? AppTheme.onSurfaceDark
                                : AppTheme.onSurfaceLight)),
                  ),
                  TextButton(
                    onPressed: () => context.push('/landing/contact'),
                    child: Text('Contact',
                        style: GoogleFonts.manrope(
                            fontSize: 12,
                            color: isDark
                                ? AppTheme.onSurfaceDark
                                : AppTheme.onSurfaceLight)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
