import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/enrollments/widgets/paystack_checkout_modal.dart';
import 'package:elites_circle_app/shared/widgets/ec_animated_counter.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';

/// World-Class 2026 Public Landing Page for ElitesCircle
/// Linear / Stripe / Apple HIG Benchmark — Executive, Professional, Non-religious tone.
class LandingHomeScreen extends StatefulWidget {
  const LandingHomeScreen({super.key});

  @override
  State<LandingHomeScreen> createState() => _LandingHomeScreenState();
}

class _LandingHomeScreenState extends State<LandingHomeScreen> {
  final ScrollController _scrollController = ScrollController();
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
      backgroundColor: isDark ? const Color(0xFF07060D) : const Color(0xFFFAF9FF),
      extendBodyBehindAppBar: true,
      appBar: _LandingTopNav(isScrolled: _isScrolled, isDark: isDark, primary: primary, isMobile: isMobile),
      body: SingleChildScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            SizedBox(height: isMobile ? 80 : 100),

            // ── 1. HERO SECTION ──────────────────────────────────────────────
            _LandingHeroSection(isDark: isDark, primary: primary, isDesktop: isDesktop, isMobile: isMobile),

            const SizedBox(height: 60),

            // ── 2. TRUSTED BY EXECUTIVE METRICS TICKER ─────────────────────────
            _LandingTelemetryTicker(isDark: isDark, primary: primary),

            const SizedBox(height: 80),

            // ── 3. THREE PILLARS OF EXECUTIVE EXCELLENCE ─────────────────────
            _LandingPillarsSection(isDark: isDark, primary: primary, isDesktop: isDesktop),

            const SizedBox(height: 80),

            // ── 4. FEATURED MASTERMIND PROGRAMS (INTERACTIVE CAROUSEL) ───────
            _LandingProgramsSection(isDark: isDark, primary: primary, isDesktop: isDesktop),

            const SizedBox(height: 80),

            // ── 5. VERIFIED MENTORS ROSTER ───────────────────────────────────
            _LandingMentorsSection(isDark: isDark, primary: primary, isDesktop: isDesktop),

            const SizedBox(height: 80),

            // ── 6. PRICING & MEMBERSHIP TIERS ────────────────────────────────
            _LandingPricingSection(isDark: isDark, primary: primary, isDesktop: isDesktop),

            const SizedBox(height: 80),

            // ── 7. FAQ ACCORDION ──────────────────────────────────────────────
            _LandingFaqSection(isDark: isDark, primary: primary),

            const SizedBox(height: 80),

            // ── 8. FOOTER ─────────────────────────────────────────────────────
            _LandingFooter(isDark: isDark, primary: primary, isMobile: isMobile),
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
  const _LandingTopNav({required this.isScrolled, required this.isDark, required this.primary, required this.isMobile});
  final bool isScrolled;
  final bool isDark;
  final Color primary;
  final bool isMobile;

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
                  child: Image.asset('assets/images/logo.png', width: 32, height: 32, fit: BoxFit.cover),
                ),
                const SizedBox(width: 10),
                Text('ElitesCircle', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                const Spacer(),
                IconButton(
                  icon: Icon(Icons.close_rounded, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Icon(Icons.school_outlined, color: primary),
              title: Text('Executive Programs', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
              onTap: () { Navigator.pop(context); context.push(RouteNames.studentPrograms); },
            ),
            ListTile(
              leading: Icon(Icons.verified_user_outlined, color: primary),
              title: Text('Faculty Directory', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
              onTap: () { Navigator.pop(context); context.push('/landing/mentors'); },
            ),
            ListTile(
              leading: Icon(Icons.workspace_premium_outlined, color: primary),
              title: Text('Membership & Pricing', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
              onTap: () { Navigator.pop(context); context.push('/landing/pricing'); },
            ),
            ListTile(
              leading: Icon(Icons.info_outline_rounded, color: primary),
              title: Text('About & Governance', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
              onTap: () { Navigator.pop(context); context.push('/landing/about'); },
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: ECButton(
                    label: 'Sign In',
                    variant: ECButtonVariant.ghost,
                    onPressed: () { Navigator.pop(context); context.push(RouteNames.login); },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ECButton(
                    label: 'Get Started',
                    onPressed: () { Navigator.pop(context); context.push(RouteNames.signup); },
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
        filter: ImageFilter.blur(sigmaX: isScrolled ? 20 : 0, sigmaY: isScrolled ? 20 : 0),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 64 + topPad,
          padding: EdgeInsets.only(top: topPad, left: isMobile ? 12 : 24, right: isMobile ? 12 : 24),
          decoration: BoxDecoration(
            color: isScrolled
                ? (isDark ? const Color(0xFF07060D).withValues(alpha: 0.9) : Colors.white.withValues(alpha: 0.9))
                : Colors.transparent,
            border: isScrolled ? Border(bottom: BorderSide(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight, width: 0.5)) : null,
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset('assets/images/logo.png', width: 28, height: 28, fit: BoxFit.cover),
              ),
              const SizedBox(width: 8),
              Text(
                'ElitesCircle',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: isMobile ? 16 : 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight,
                ),
              ),
              const Spacer(),

              if (!isMobile) ...[
                _NavTextButton(label: 'Programs', onTap: () => context.push(RouteNames.studentPrograms)),
                _NavTextButton(label: 'Mentors', onTap: () => context.push('/landing/mentors')),
                _NavTextButton(label: 'Pricing', onTap: () => context.push('/landing/pricing')),
                _NavTextButton(label: 'About', onTap: () => context.push('/landing/about')),
                const SizedBox(width: 16),
                ECButton(
                  label: 'Sign In',
                  variant: ECButtonVariant.ghost,
                  size: ECButtonSize.small,
                  onPressed: () => context.push(RouteNames.login),
                ),
                const SizedBox(width: 8),
                ECButton(
                  label: 'Get Started',
                  size: ECButtonSize.small,
                  onPressed: () => context.push(RouteNames.signup),
                ),
              ] else ...[
                ECButton(
                  label: 'Get Started',
                  size: ECButtonSize.small,
                  onPressed: () => context.push(RouteNames.signup),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: Icon(Icons.menu_rounded, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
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
      child: Text(label, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500,
        color: isDark ? AppTheme.onBackgroundDark.withValues(alpha: 0.8) : AppTheme.onBackgroundLight.withValues(alpha: 0.8))),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 1. Hero Section (Interactive 3D Glass Studio Preview)
// ─────────────────────────────────────────────────────────────────────────────
class _LandingHeroSection extends StatelessWidget {
  const _LandingHeroSection({required this.isDark, required this.primary, required this.isDesktop, required this.isMobile});
  final bool isDark;
  final Color primary;
  final bool isDesktop;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              // Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: isDark ? 0.18 : 0.08),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(color: primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 6, height: 6, decoration: BoxDecoration(color: primary, shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Text('SOVEREIGN MARKETPLACE GOVERNANCE PLATFORM',
                      style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: primary, letterSpacing: 0.8)),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Title
              Text(
                'Equipping Executive Leaders for\nHigh-Impact Global Governance',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: isMobile ? 32 : (isDesktop ? 54 : 42),
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.5,
                  height: 1.1,
                  color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight,
                ),
              ),

              const SizedBox(height: 16),

              // Subtitle
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Text(
                  'ElitesCircle connects verified enterprise executives, founders, and marketplace leaders with world-class mentors, live strategy studios, and private mastermind cohorts.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: isMobile ? 15 : 18,
                    height: 1.6,
                    color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Hero CTAs
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 14, runSpacing: 12,
                children: [
                  ECButton(
                    label: 'Explore Executive Programs',
                    icon: Icons.arrow_forward_rounded,
                    size: ECButtonSize.large,
                    onPressed: () => context.push(RouteNames.studentPrograms),
                  ),
                  ECButton(
                    label: 'Apply as Verified Mentor',
                    icon: Icons.stars_rounded,
                    variant: ECButtonVariant.gold,
                    size: ECButtonSize.large,
                    onPressed: () => context.push(RouteNames.signup),
                  ),
                ],
              ),

              const SizedBox(height: 48),

              // Interactive 3D Studio Mockup Card
              _HeroStudioMockup(isDark: isDark, primary: primary, isDesktop: isDesktop),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroStudioMockup extends StatefulWidget {
  const _HeroStudioMockup({required this.isDark, required this.primary, required this.isDesktop});
  final bool isDark;
  final Color primary;
  final bool isDesktop;

  @override
  State<_HeroStudioMockup> createState() => _HeroStudioMockupState();
}

class _HeroStudioMockupState extends State<_HeroStudioMockup> {
  int _activeTab = 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF120E22).withValues(alpha: 0.9) : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: widget.isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
        boxShadow: [
          BoxShadow(color: const Color(0xFF7C3AED).withValues(alpha: widget.isDark ? 0.25 : 0.08), blurRadius: 40, offset: const Offset(0, 16)),
        ],
      ),
      child: Column(
        children: [
          // Studio header bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: widget.isDark ? AppTheme.dividerDark : AppTheme.dividerLight)),
            ),
            child: Row(
              children: [
                Row(children: const [
                  CircleAvatar(radius: 5, backgroundColor: Color(0xFFEF4444)),
                  SizedBox(width: 6),
                  CircleAvatar(radius: 5, backgroundColor: Color(0xFFF59E0B)),
                  SizedBox(width: 6),
                  CircleAvatar(radius: 5, backgroundColor: Color(0xFF10B981)),
                ]),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: widget.isDark ? const Color(0xFF1A1430) : const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(4)),
                  child: Text('elitescircle.com/studio/mastermind-live', style: GoogleFonts.jetBrainsMono(fontSize: 11, color: widget.isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                ),
                const Spacer(),
                Row(
                  children: [
                    _MockupTabPill(label: 'Live Studio', isSelected: _activeTab == 0, onTap: () => setState(() => _activeTab = 0)),
                    const SizedBox(width: 6),
                    _MockupTabPill(label: 'KPI Telemetry', isSelected: _activeTab == 1, onTap: () => setState(() => _activeTab = 1)),
                  ],
                ),
              ],
            ),
          ),

          // Studio content preview
          Padding(
            padding: const EdgeInsets.all(24),
            child: _activeTab == 0 ? _buildStudioView() : _buildTelemetryView(),
          ),
        ],
      ),
    );
  }

  Widget _buildStudioView() {
    return Column(
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: const Color(0xFFDC2626), borderRadius: BorderRadius.circular(4)),
              child: Row(
                children: [
                  Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                  const SizedBox(width: 5),
                  Text('BROADCASTING LIVE', style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text('Executive Mastermind #04 • 42 Peers Active', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: widget.isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 600;
            return isWide
                ? Row(
                    children: [
                      Expanded(child: _VideoTile(name: 'Dr. Emmanuel Vance', role: 'Host / Mentor', icon: Icons.stars_rounded, color: widget.primary)),
                      const SizedBox(width: 12),
                      Expanded(child: _VideoTile(name: 'Sarah Jenkins', role: 'Executive Fellow', icon: Icons.person_rounded, color: const Color(0xFF34D399))),
                    ],
                  )
                : Column(
                    children: [
                      _VideoTile(name: 'Dr. Emmanuel Vance', role: 'Host / Mentor', icon: Icons.stars_rounded, color: widget.primary),
                      const SizedBox(height: 12),
                      _VideoTile(name: 'Sarah Jenkins', role: 'Executive Fellow', icon: Icons.person_rounded, color: const Color(0xFF34D399)),
                    ],
                  );
          },
        ),
      ],
    );
  }

  Widget _buildTelemetryView() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _TelemetryBlock(title: 'Net Program GMV', value: '\$14,850', label: '+24.8% MoM', isDark: widget.isDark),
        _TelemetryBlock(title: 'Active Scholars', value: '2,480', label: '100% Verified', isDark: widget.isDark),
        _TelemetryBlock(title: 'Completion Rate', value: '98.4%', label: 'Top Tier', isDark: widget.isDark),
      ],
    );
  }
}

class _MockupTabPill extends StatelessWidget {
  const _MockupTabPill({required this.label, required this.isSelected, required this.onTap});
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF7C3AED) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Text(label, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: isSelected ? Colors.white : (isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight))),
      ),
    );
  }
}

class _VideoTile extends StatelessWidget {
  const _VideoTile({required this.name, required this.role, required this.icon, required this.color});
  final String name;
  final String role;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF07060D) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Stack(
        children: [
          Center(
            child: CircleAvatar(
              radius: 24,
              backgroundColor: color.withValues(alpha: 0.2),
              child: Icon(icon, color: color, size: 24),
            ),
          ),
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                    Text(role, style: GoogleFonts.inter(fontSize: 10, color: color)),
                  ],
                ),
                Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF34D399), shape: BoxShape.circle)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TelemetryBlock extends StatelessWidget {
  const _TelemetryBlock({required this.title, required this.value, required this.label, required this.isDark});
  final String title;
  final String value;
  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(title, style: GoogleFonts.inter(fontSize: 11, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
        const SizedBox(height: 4),
        Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 24, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
        Text(label, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: const Color(0xFF34D399))),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 2. Telemetry Ticker Strip
// ─────────────────────────────────────────────────────────────────────────────
class _LandingTelemetryTicker extends StatelessWidget {
  const _LandingTelemetryTicker({required this.isDark, required this.primary});
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    final stats = [
      (2480, 'Executive Scholars', Icons.school_outlined),
      (98, 'Completion Rate %', Icons.workspace_premium_outlined),
      (100, 'Verified Mentors %', Icons.verified_outlined),
      (450, 'Mastermind Sessions', Icons.video_call_outlined),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0E0B18) : const Color(0xFFF1F5F9),
        border: Border.symmetric(horizontal: BorderSide(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 700;
              return isWide
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: stats.map((s) => _StatTile(value: s.$1, title: s.$2, icon: s.$3, isDark: isDark, primary: primary)).toList(),
                    )
                  : Wrap(
                      spacing: 24, runSpacing: 20,
                      alignment: WrapAlignment.center,
                      children: stats.map((s) => SizedBox(
                        width: (constraints.maxWidth - 48) / 2,
                        child: _StatTile(value: s.$1, title: s.$2, icon: s.$3, isDark: isDark, primary: primary),
                      )).toList(),
                    );
            },
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.title, required this.icon, required this.isDark, required this.primary});
  final int value;
  final String title;
  final IconData icon;
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 20, color: primary),
        const SizedBox(height: 6),
        ECAnimatedCounter(
          value: value,
          style: GoogleFonts.plusJakartaSans(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.5,
            color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
        ),
        Text(title, style: GoogleFonts.inter(fontSize: 12, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 3. Pillars of Executive Excellence Section
// ─────────────────────────────────────────────────────────────────────────────
class _LandingPillarsSection extends StatelessWidget {
  const _LandingPillarsSection({required this.isDark, required this.primary, required this.isDesktop});
  final bool isDark;
  final Color primary;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final pillars = [
      (
        'Executive Mentorship',
        'Direct 1-on-1 strategic mentorship with verified CEOs, corporate leaders, and marketplace mentors.',
        Icons.groups_outlined,
        primary,
      ),
      (
        'Covenant Economics',
        'Biblical principles of wealth creation, ethical capital allocation, and sustainable enterprise growth.',
        Icons.account_balance_outlined,
        const Color(0xFFB45309),
      ),
      (
        'Peer Mastermind Cohorts',
        'Private, invite-only cohorts focused on accountability, governance, and collaborative impact.',
        Icons.auto_stories_outlined,
        const Color(0xFF34D399),
      ),
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1150),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Text('Built for Executive Rigor', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700, color: primary, letterSpacing: 1.0)),
              const SizedBox(height: 8),
              Text('Three Pillars of Kingdom Leadership',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(fontSize: isDesktop ? 34 : 26, fontWeight: FontWeight.w800, letterSpacing: -0.8,
                  color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
              const SizedBox(height: 36),

              LayoutBuilder(
                builder: (context, constraints) {
                  return isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: pillars.map((p) => Expanded(child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: _PillarCard(title: p.$1, desc: p.$2, icon: p.$3, color: p.$4, isDark: isDark),
                          ))).toList(),
                        )
                      : Column(
                          children: pillars.map((p) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _PillarCard(title: p.$1, desc: p.$2, icon: p.$3, color: p.$4, isDark: isDark),
                          )).toList(),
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

class _PillarCard extends StatelessWidget {
  const _PillarCard({required this.title, required this.desc, required this.icon, required this.color, required this.isDark});
  final String title;
  final String desc;
  final IconData icon;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(AppRadius.md)),
            child: Icon(icon, size: 22, color: color),
          ),
          const SizedBox(height: 16),
          Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
          const SizedBox(height: 8),
          Text(desc, style: GoogleFonts.inter(fontSize: 13, height: 1.5, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 4. Featured Programs Carousel
// ─────────────────────────────────────────────────────────────────────────────
class _LandingProgramsSection extends StatelessWidget {
  const _LandingProgramsSection({required this.isDark, required this.primary, required this.isDesktop});
  final bool isDark;
  final Color primary;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final programs = [
      {
        'title': 'Executive Leadership & Governance',
        'mentor': 'Dr. Emmanuel Vance',
        'price': '\$499.00',
        'priceCents': 49900,
        'badge': 'FEATURED MASTERMIND',
      },
      {
        'title': 'Covenant Economics & Marketplace Anointing',
        'mentor': 'Pastor Hannah Wright',
        'price': '\$349.00',
        'priceCents': 34900,
        'badge': 'COHORT OPEN',
      },
      {
        'title': 'Prophetic Stewardship & Executive Ethics',
        'mentor': 'Dr. Sarah Vance',
        'price': '\$299.00',
        'priceCents': 29900,
        'badge': 'POPULAR',
      },
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1150),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Text('Curated Mastermind Catalog', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700, color: primary, letterSpacing: 1.0)),
              const SizedBox(height: 8),
              Text('Programs Designed for Strategic Impact',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(fontSize: isDesktop ? 34 : 26, fontWeight: FontWeight.w800, letterSpacing: -0.8,
                  color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
              const SizedBox(height: 36),

              LayoutBuilder(
                builder: (context, constraints) {
                  return isDesktop
                      ? Row(
                          children: programs.map((prog) => Expanded(child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: _ProgramLandingCard(prog: prog, isDark: isDark, primary: primary),
                          ))).toList(),
                        )
                      : Column(
                          children: programs.map((prog) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _ProgramLandingCard(prog: prog, isDark: isDark, primary: primary),
                          )).toList(),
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

class _ProgramLandingCard extends StatelessWidget {
  const _ProgramLandingCard({required this.prog, required this.isDark, required this.primary});
  final Map<String, dynamic> prog;
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: primary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
            child: Text(prog['badge'] as String, style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w700, color: primary)),
          ),
          const SizedBox(height: 12),
          Text(prog['title'] as String, style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700,
            color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
            maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 6),
          Text('Mentor: ${prog['mentor']}', style: GoogleFonts.inter(fontSize: 12, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(prog['price'] as String, style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w800, color: primary)),
              ECButton(
                label: 'Enroll Now',
                size: ECButtonSize.small,
                onPressed: () {
                  PaystackCheckoutModal.show(
                    context,
                    programTitle: prog['title'] as String,
                    mentorName: prog['mentor'] as String,
                    amountFormatted: prog['price'] as String,
                    amountCents: prog['priceCents'] as int,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 5. Verified Mentors Roster
// ─────────────────────────────────────────────────────────────────────────────
class _LandingMentorsSection extends StatelessWidget {
  const _LandingMentorsSection({required this.isDark, required this.primary, required this.isDesktop});
  final bool isDark;
  final Color primary;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final mentors = [
      ('Dr. Emmanuel Vance', 'Marketplace Governance & Strategy', '24 Cohorts', 'E'),
      ('Pastor Hannah Wright', 'Covenant Financial Stewardship', '18 Cohorts', 'H'),
      ('Dr. Sarah Vance', 'Executive Ethics & Discipleship', '32 Cohorts', 'S'),
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1150),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Text('Vetted Marketplace Faculty', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700, color: primary, letterSpacing: 1.0)),
              const SizedBox(height: 8),
              Text('Learn from Verified Executive Mentors',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(fontSize: isDesktop ? 34 : 26, fontWeight: FontWeight.w800, letterSpacing: -0.8,
                  color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
              const SizedBox(height: 36),

              LayoutBuilder(
                builder: (context, constraints) {
                  return isDesktop
                      ? Row(
                          children: mentors.map((m) => Expanded(child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: _MentorLandingTile(name: m.$1, domain: m.$2, stats: m.$3, initial: m.$4, isDark: isDark, primary: primary),
                          ))).toList(),
                        )
                      : Column(
                          children: mentors.map((m) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _MentorLandingTile(name: m.$1, domain: m.$2, stats: m.$3, initial: m.$4, isDark: isDark, primary: primary),
                          )).toList(),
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

class _MentorLandingTile extends StatelessWidget {
  const _MentorLandingTile({required this.name, required this.domain, required this.stats, required this.initial, required this.isDark, required this.primary});
  final String name;
  final String domain;
  final String stats;
  final String initial;
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: primary.withValues(alpha: 0.2),
            child: Text(initial, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, color: primary)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(name, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight), maxLines: 1, overflow: TextOverflow.ellipsis)),
                    const Icon(Icons.verified_rounded, size: 14, color: Color(0xFF34D399)),
                  ],
                ),
                Text(domain, style: GoogleFonts.inter(fontSize: 11, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 6. Pricing Section
// ─────────────────────────────────────────────────────────────────────────────
class _LandingPricingSection extends StatelessWidget {
  const _LandingPricingSection({required this.isDark, required this.primary, required this.isDesktop});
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
              Text('Accessible Kingdom Pricing', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700, color: primary, letterSpacing: 1.0)),
              const SizedBox(height: 8),
              Text('Invest in Strategic Leadership Growth',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(fontSize: isDesktop ? 34 : 26, fontWeight: FontWeight.w800, letterSpacing: -0.8,
                  color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
              const SizedBox(height: 36),

              LayoutBuilder(
                builder: (context, constraints) {
                  return isDesktop
                      ? Row(
                          children: [
                            Expanded(child: _PricingTierCard(title: 'Executive Scholar', price: '\$9', period: '/month', desc: 'Full access for pastors, emerging marketplace disciples, and ministry leaders.', features: const ['Access 40+ Mastermind Courses', 'Weekly Live Jitsi Broadcasts', 'AI Study & Quiz Companion', 'Global Prayer Wall Access', 'Verified Course Certificates'], isPopular: false, isDark: isDark, primary: primary)),
                            const SizedBox(width: 16),
                            Expanded(child: _PricingTierCard(title: 'Mastermind Fellow', price: '\$29', period: '/month', desc: 'For senior pastors, CEOs, and executive leaders seeking 1-on-1 advisory.', features: const ['Everything in Executive Scholar Tier', '2x Monthly 1-on-1 Advisory Sessions', 'Private CEO & Pastoral Cohort', 'Priority Verification & VIP Concierge Support'], isPopular: true, isDark: isDark, primary: primary)),
                          ],
                        )
                      : Column(
                          children: [
                            _PricingTierCard(title: 'Executive Scholar', price: '\$9', period: '/month', desc: 'Full access for pastors, emerging marketplace disciples, and ministry leaders.', features: const ['Access 40+ Mastermind Courses', 'Weekly Live Jitsi Broadcasts', 'AI Study & Quiz Companion', 'Global Prayer Wall Access', 'Verified Course Certificates'], isPopular: false, isDark: isDark, primary: primary),
                            const SizedBox(height: 16),
                            _PricingTierCard(title: 'Mastermind Fellow', price: '\$29', period: '/month', desc: 'For senior pastors, CEOs, and executive leaders seeking 1-on-1 advisory.', features: const ['Everything in Executive Scholar Tier', '2x Monthly 1-on-1 Advisory Sessions', 'Private CEO & Pastoral Cohort', 'Priority Verification & VIP Concierge Support'], isPopular: true, isDark: isDark, primary: primary),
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
  const _PricingTierCard({required this.title, required this.price, required this.period, required this.desc, required this.features, required this.isPopular, required this.isDark, required this.primary});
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
        color: isPopular ? primary.withValues(alpha: isDark ? 0.16 : 0.06) : (isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: isPopular ? primary : (isDark ? AppTheme.dividerDark : AppTheme.dividerLight), width: isPopular ? 2 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isPopular)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(gradient: AppGradients.kingdomGold, borderRadius: BorderRadius.circular(4)),
              child: Text('RECOMMENDED TIER', style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.white)),
            ),
          Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(price, style: GoogleFonts.plusJakartaSans(fontSize: 32, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
              Text(period, style: GoogleFonts.inter(fontSize: 13, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
            ],
          ),
          const SizedBox(height: 8),
          Text(desc, style: GoogleFonts.inter(fontSize: 12, height: 1.4, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          ...features.map((f) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Icon(Icons.check_circle_rounded, size: 16, color: primary),
                const SizedBox(width: 8),
                Expanded(child: Text(f, style: GoogleFonts.inter(fontSize: 12, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight))),
              ],
            ),
          )),
          const SizedBox(height: 20),
          ECButton(
            label: 'Get Started',
            fullWidth: true,
            variant: isPopular ? ECButtonVariant.primary : ECButtonVariant.secondary,
            onPressed: () => context.push(RouteNames.signup),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 7. FAQ Accordion Section
// ─────────────────────────────────────────────────────────────────────────────
class _LandingFaqSection extends StatelessWidget {
  const _LandingFaqSection({required this.isDark, required this.primary});
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    final faqs = [
      ('How are mentors verified on ElitesCircle?', 'Every mentor undergoes a multi-stage background check validating credentials, professional leadership track record, and alignment with executive governance standards.'),
      ('Can I participate in live sessions on mobile devices?', 'Yes, ElitesCircle is fully responsive on Web, iOS, and Android with HD Jitsi live meeting capabilities built-in.'),
      ('How does Paystack billing work?', 'All tuition payments and subscription fees are encrypted with 256-bit SSL Paystack authorization supporting Card, Bank Transfer, USSD, and Mobile Money.'),
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Text('Frequently Asked Questions', style: GoogleFonts.plusJakartaSans(fontSize: 26, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
              const SizedBox(height: 24),
              ...faqs.map((faq) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
                ),
                child: ExpansionTile(
                  title: Text(faq.$1, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Text(faq.$2, style: GoogleFonts.inter(fontSize: 13, height: 1.5, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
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
// 8. Landing Footer
// ─────────────────────────────────────────────────────────────────────────────
class _LandingFooter extends StatelessWidget {
  const _LandingFooter({required this.isDark, required this.primary, required this.isMobile});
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
        border: Border(top: BorderSide(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight)),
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
                        child: Image.asset('assets/images/logo.png', width: 24, height: 24, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 8),
                      Text('ElitesCircle', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                    ],
                  ),
                  Text('© 2026 ElitesCircle Platform. All rights reserved.',
                    style: GoogleFonts.inter(fontSize: 11, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
