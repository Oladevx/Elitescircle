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

            const SizedBox(height: 48),

            // ── HERO TRUST BAR ───────────────────────────────────────────────
            _HeroTrustBar(isDark: isDark, primary: primary),

            const SizedBox(height: 60),

            // ── 2. TRUSTED BY EXECUTIVE METRICS TICKER ─────────────────────────
            _LandingTelemetryTicker(isDark: isDark, primary: primary),

            const SizedBox(height: 48),

            // ── ENTERPRISE & MINISTRY PARTNER LOGOS ──────────────────────────
            _PartnerLogosSection(isDark: isDark, isDesktop: isDesktop),

            const SizedBox(height: 80),

            // ── 3. THREE PILLARS OF EXECUTIVE EXCELLENCE ─────────────────────
            _LandingPillarsSection(isDark: isDark, primary: primary, isDesktop: isDesktop),

            const SizedBox(height: 80),

            // ── COMMUNITY PRODUCT-IN-ACTION SHOWCASE ──────────────────────────
            _CommunityShowcaseSection(isDark: isDark, primary: primary, isDesktop: isDesktop),

            const SizedBox(height: 80),

            // ── 4. FEATURED MASTERMIND PROGRAMS (INTERACTIVE CAROUSEL) ───────
            _LandingProgramsSection(isDark: isDark, primary: primary, isDesktop: isDesktop),

            const SizedBox(height: 80),

            // ── 5. VERIFIED MENTORS ROSTER ───────────────────────────────────
            _LandingMentorsSection(isDark: isDark, primary: primary, isDesktop: isDesktop),

            const SizedBox(height: 80),

            // ── VERIFIED MEMBER SUCCESS STORIES & VIDEO TESTIMONIALS ──────────
            _TestimonialsSection(isDark: isDark, primary: primary, isDesktop: isDesktop),

            const SizedBox(height: 80),

            // ── 6. PRICING & MEMBERSHIP TIERS ────────────────────────────────
            _LandingPricingSection(isDark: isDark, primary: primary, isDesktop: isDesktop),

            const SizedBox(height: 48),

            // ── TRUST & MEDIA ACCREDITATION STRIP ────────────────────────────
            _TrustAccreditationStrip(isDark: isDark, primary: primary),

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
                'The Executive Mastermind for\nSenior Pastors & Marketplace Leaders',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: isMobile ? 30 : (isDesktop ? 52 : 40),
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.5,
                  height: 1.1,
                  color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight,
                ),
              ),

              const SizedBox(height: 16),

              // Subtitle
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Text(
                  'Connect with vetted senior pastors and enterprise CEOs in private mastermind cohorts. Access 1-on-1 advisory, AI study companions, and live HD video studios in one unified hub.',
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
                    label: 'Join Executive Mastermind',
                    icon: Icons.arrow_forward_rounded,
                    size: ECButtonSize.large,
                    onPressed: () => context.push(RouteNames.signup),
                  ),
                  ECButton(
                    label: 'Explore Executive Programs',
                    icon: Icons.school_rounded,
                    variant: ECButtonVariant.gold,
                    size: ECButtonSize.large,
                    onPressed: () => context.push(RouteNames.studentPrograms),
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
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: widget.isDark ? AppTheme.dividerDark : AppTheme.dividerLight)),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 500;
                return isCompact
                    ? Column(
                        children: [
                          Row(
                            children: [
                              Row(children: const [
                                CircleAvatar(radius: 4, backgroundColor: Color(0xFFEF4444)),
                                SizedBox(width: 5),
                                CircleAvatar(radius: 4, backgroundColor: Color(0xFFF59E0B)),
                                SizedBox(width: 5),
                                CircleAvatar(radius: 4, backgroundColor: Color(0xFF10B981)),
                              ]),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(color: widget.isDark ? const Color(0xFF1A1430) : const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(4)),
                                  child: Text('elitescircle.com/studio',
                                    style: GoogleFonts.jetBrainsMono(fontSize: 10, color: widget.isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight),
                                    maxLines: 1, overflow: TextOverflow.ellipsis),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _MockupTabPill(label: 'Live Studio', isSelected: _activeTab == 0, onTap: () => setState(() => _activeTab = 0)),
                              const SizedBox(width: 6),
                              _MockupTabPill(label: 'KPI Telemetry', isSelected: _activeTab == 1, onTap: () => setState(() => _activeTab = 1)),
                            ],
                          ),
                        ],
                      )
                    : Row(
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
                      );
              },
            ),
          ),

          // Studio content preview
          Padding(
            padding: const EdgeInsets.all(16),
            child: _activeTab == 0 ? _buildStudioView() : _buildTelemetryView(),
          ),
        ],
      ),
    );
  }

  Widget _buildStudioView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: const Color(0xFFDC2626), borderRadius: BorderRadius.circular(4)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                  const SizedBox(width: 5),
                  Text('BROADCASTING LIVE', style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.white)),
                ],
              ),
            ),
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
        'Pastoral & Spiritual Support',
        'Personal encouragement, spiritual cover, and confidential guidance for senior pastors, ministry leaders, and their families.',
        Icons.volunteer_activism_outlined,
        primary,
      ),
      (
        'Kingdom Business & Wealth Stewardship',
        'Practical wisdom on ethical wealth creation, business scaling, corporate governance, and sustainable gospel impact.',
        Icons.account_balance_outlined,
        const Color(0xFFB45309),
      ),
      (
        'Confidential Peer Mastermind Circles',
        'Safe, high-trust spaces to share real leadership challenges, pray together, exchange ideas, and build lifelong relationships.',
        Icons.groups_outlined,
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
              Text('Anchored in Truth & Integrity', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700, color: primary, letterSpacing: 1.0)),
              const SizedBox(height: 8),
              Text('Three Foundations for Your Leadership Journey',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(fontSize: isDesktop ? 34 : 24, fontWeight: FontWeight.w800, letterSpacing: -0.8,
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
// 5. Verified Mentors Roster (Elite Mentor Showcase)
// ─────────────────────────────────────────────────────────────────────────────
class _LandingMentorsSection extends StatelessWidget {
  const _LandingMentorsSection({required this.isDark, required this.primary, required this.isDesktop});
  final bool isDark;
  final Color primary;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final mentors = [
      {
        'name': 'Dr. Emmanuel Vance',
        'initial': 'E',
        'title': 'Senior Pastor & Marketplace Mentor',
        'bio': 'A seasoned ministry founder and executive leader who has guided over 80 pastors and Kingdom entrepreneurs in building healthy, ethical organizations with spiritual integrity.',
        'expertise': 'Pastoral Care & Strategic Governance',
        'experience': '22+ Years in Ministry & Leadership',
        'programs': '4 Active Mastermind Cohorts',
        'studentsTaught': '1,240+ Leaders Mentored',
        'rating': '4.98',
        'reviewsCount': '142 Reviews',
        'nextSession': 'Next Live Gathering: Thursday 6:00 PM GMT',
      },
      {
        'name': 'Pastor Hannah Wright',
        'initial': 'H',
        'title': 'Covenant Wealth & Stewardship Advisor',
        'bio': 'Managing Director at Kingdom Capital Partners helping Christian business owners and pastors manage resources faithfully, build ethical wealth, and support gospel impact.',
        'expertise': 'Biblical Economics & Business Ethics',
        'experience': '16+ Years in Corporate & Ministry Stewardship',
        'programs': '3 Active Mastermind Cohorts',
        'studentsTaught': '890+ Leaders Mentored',
        'rating': '4.96',
        'reviewsCount': '98 Reviews',
        'nextSession': 'Next Live Gathering: Friday 4:00 PM GMT',
      },
      {
        'name': 'Dr. Sarah Vance',
        'initial': 'S',
        'title': 'Pastoral Wellness & Executive Coach',
        'bio': 'Author and senior ministry consultant dedicated to helping ministry leaders build personal resilience, prevent leadership burnout, and cultivate healthy team cultures.',
        'expertise': 'Pastoral Resilience & Team Growth',
        'experience': '19+ Years in Ministry Coaching',
        'programs': '5 Active Mastermind Cohorts',
        'studentsTaught': '1,560+ Leaders Mentored',
        'rating': '4.99',
        'reviewsCount': '184 Reviews',
        'nextSession': 'Next Live Gathering: Saturday 7:00 PM GMT',
      },
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Text('Vetted Spiritual & Business Faculty', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700, color: primary, letterSpacing: 1.0)),
              const SizedBox(height: 8),
              Text('Walk with Seasoned Spiritual & Marketplace Mentors',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(fontSize: isDesktop ? 34 : 24, fontWeight: FontWeight.w800, letterSpacing: -0.8,
                  color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
              const SizedBox(height: 36),

              LayoutBuilder(
                builder: (context, constraints) {
                  return isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: mentors.map((m) => Expanded(child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: _EliteMentorCard(mentor: m, isDark: isDark, primary: primary),
                          ))).toList(),
                        )
                      : Column(
                          children: mentors.map((m) => Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: _EliteMentorCard(mentor: m, isDark: isDark, primary: primary),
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

class _EliteMentorCard extends StatelessWidget {
  const _EliteMentorCard({required this.mentor, required this.isDark, required this.primary});
  final Map<String, dynamic> mentor;
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Avatar, Name, Title, Verification
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: primary.withValues(alpha: 0.2),
                    child: Text(
                      mentor['initial'] as String,
                      style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.w800, color: primary),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: const Icon(Icons.verified_rounded, size: 16, color: Color(0xFF34D399)),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mentor['name'] as String,
                      style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mentor['title'] as String,
                      style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: primary),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: isDark ? Colors.white10 : const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(4)),
                      child: Text(
                        mentor['experience'] as String,
                        style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Expertise Tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: primary.withValues(alpha: 0.2)),
            ),
            child: Text(
              mentor['expertise'] as String,
              style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: primary),
            ),
          ),

          const SizedBox(height: 12),

          // Bio
          Text(
            mentor['bio'] as String,
            style: GoogleFonts.inter(fontSize: 12, height: 1.5, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 14),

          // Metrics Grid: Rating, Students, Programs
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, size: 14, color: Color(0xFFF59E0B)),
                      const SizedBox(width: 4),
                      Text(
                        '${mentor['rating']} (${mentor['reviewsCount']})',
                        style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
                      ),
                    ],
                  ),
                  Text('Rating & Reviews', style: GoogleFonts.inter(fontSize: 9, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    mentor['studentsTaught'] as String,
                    style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
                  ),
                  Text('Leaders Mentored', style: GoogleFonts.inter(fontSize: 9, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Upcoming Session Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF18132A) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
            ),
            child: Row(
              children: [
                const Icon(Icons.videocam_rounded, size: 14, color: Color(0xFF34D399)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    mentor['nextSession'] as String,
                    style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // CTA Buttons: Book Consultation & View Bio Modal
          Row(
            children: [
              Expanded(
                child: ECButton(
                  label: 'Book 1-on-1',
                  size: ECButtonSize.small,
                  onPressed: () {
                    PaystackCheckoutModal.show(
                      context,
                      programTitle: '1-on-1 Advisory Session with ${mentor['name']}',
                      mentorName: mentor['name'] as String,
                      amountFormatted: '\$150.00',
                      amountCents: 15000,
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              ECButton(
                label: 'View Bio',
                variant: ECButtonVariant.secondary,
                size: ECButtonSize.small,
                onPressed: () => _showPublicMentorBioModal(context, mentor, isDark, primary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

void _showPublicMentorBioModal(BuildContext context, Map<String, dynamic> mentor, bool isDark, Color primary) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return Container(
        padding: const EdgeInsets.all(28),
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F0B1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: isDark ? Colors.white24 : Colors.black12, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: primary.withValues(alpha: 0.2),
                    child: Text(mentor['initial'] as String, style: GoogleFonts.plusJakartaSans(fontSize: 24, fontWeight: FontWeight.bold, color: primary)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(mentor['name'] as String, style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                        Text(mentor['title'] as String, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: primary)),
                        const SizedBox(height: 4),
                        Text(mentor['experience'] as String, style: GoogleFonts.inter(fontSize: 11, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text('About Mentor', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
              const SizedBox(height: 8),
              Text(mentor['bio'] as String, style: GoogleFonts.inter(fontSize: 14, height: 1.6, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mastermind Programs', style: GoogleFonts.inter(fontSize: 11, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                      Text(mentor['programs'] as String, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Leaders Mentored', style: GoogleFonts.inter(fontSize: 11, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                      Text(mentor['studentsTaught'] as String, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 32),
              ECButton(
                label: 'Book 1-on-1 Advisory Session',
                fullWidth: true,
                size: ECButtonSize.large,
                onPressed: () {
                  Navigator.pop(ctx);
                  PaystackCheckoutModal.show(
                    context,
                    programTitle: '1-on-1 Advisory Session with ${mentor['name']}',
                    mentorName: mentor['name'] as String,
                    amountFormatted: '\$150.00',
                    amountCents: 15000,
                  );
                },
              ),
            ],
          ),
        ),
      );
    },
  );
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
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline_rounded, size: 12, color: isDark ? Colors.white54 : Colors.black45),
              const SizedBox(width: 4),
              Text(
                '256-bit SSL Paystack Encryption',
                style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w500, color: isDark ? Colors.white54 : Colors.black45),
              ),
            ],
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

// ─────────────────────────────────────────────────────────────────────────────
// Trust & Credibility Anchor 1: Hero Trust Bar
// ─────────────────────────────────────────────────────────────────────────────
class _HeroTrustBar extends StatelessWidget {
  const _HeroTrustBar({required this.isDark, required this.primary});
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: isDark ? 0.12 : 0.05),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: primary.withValues(alpha: 0.2)),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 16),
              Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 16),
              Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 16),
              Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 16),
              Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 16),
            ],
          ),
          Text(
            'Trusted by 2,400+ Verified Senior Pastors, Enterprise CEOs & Kingdom Founders',
            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Trust & Credibility Anchor 2: Enterprise & Ministry Partner Logos
// ─────────────────────────────────────────────────────────────────────────────
class _PartnerLogosSection extends StatelessWidget {
  const _PartnerLogosSection({required this.isDark, required this.isDesktop});
  final bool isDark;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final partnerPlaceholders = [
      '[Global Pastoral Network]',
      '[Kingdom Marketplace Alliance]',
      '[Executive Ethics Foundation]',
      '[Covenant Enterprise Guild]',
      '[Apostolic Leadership Council]',
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Text(
                'AFFILIATED ENTERPRISE & MINISTRY PARTNERS',
                style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight),
              ),
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 24,
                runSpacing: 16,
                children: partnerPlaceholders.map((logo) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.surfaceDark.withValues(alpha: 0.5) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
                  ),
                  child: Text(
                    logo,
                    style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? AppTheme.onSurfaceDark.withValues(alpha: 0.7) : AppTheme.onSurfaceLight.withValues(alpha: 0.7)),
                  ),
                )).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Trust & Credibility Anchor 3: Verified Success Stories & Video Testimonials
// ─────────────────────────────────────────────────────────────────────────────
class _TestimonialsSection extends StatelessWidget {
  const _TestimonialsSection({required this.isDark, required this.primary, required this.isDesktop});
  final bool isDark;
  final Color primary;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final testimonials = [
      {
        'name': '[Senior Pastor Case Study Placeholder]',
        'role': 'Lead Pastor, 4,500-Member Congregation',
        'quote': '"ElitesCircle provided the confidential pastoral governance and peer accountability I needed to lead our church expansion while avoiding leadership burnout."',
        'tag': 'PASTORAL CARE & GOVERNANCE',
        'hasVideo': true,
        'videoDuration': '2:45 MIN VIDEO STORY',
      },
      {
        'name': '[Marketplace CEO Case Study Placeholder]',
        'role': 'Founder & CEO, Enterprise Tech Firm',
        'quote': '"The Mastermind Fellow cohort aligned biblical ethics with capital growth. The 1-on-1 advisory sessions accelerated our market valuation by 3x in 12 months."',
        'tag': 'MARKETPLACE ANOINTING',
        'hasVideo': true,
        'videoDuration': '3:10 MIN VIDEO STORY',
      },
      {
        'name': '[Kingdom Founder Case Study Placeholder]',
        'role': 'Executive Director, Global Mission Guild',
        'quote': '"The AI Study Companion and live WebRTC Jitsi studio transformed how we train international church leaders. It is the most complete SaaS platform for ministry."',
        'tag': 'DISCIPLESHIP AUTOMATION',
        'hasVideo': false,
        'videoDuration': '',
      },
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1150),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Text('VERIFIED MEMBER SUCCESS STORIES', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w700, color: primary, letterSpacing: 1.0)),
              const SizedBox(height: 8),
              Text(
                'Real Impact for Pastors & Executives',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(fontSize: isDesktop ? 34 : 26, fontWeight: FontWeight.w800, letterSpacing: -0.8, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
              ),
              const SizedBox(height: 36),
              LayoutBuilder(
                builder: (context, constraints) {
                  return isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: testimonials.map((t) => Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: _TestimonialCard(data: t, isDark: isDark, primary: primary),
                            ),
                          )).toList(),
                        )
                      : Column(
                          children: testimonials.map((t) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _TestimonialCard(data: t, isDark: isDark, primary: primary),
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

class _TestimonialCard extends StatelessWidget {
  const _TestimonialCard({required this.data, required this.isDark, required this.primary});
  final Map<String, dynamic> data;
  final bool isDark;
  final Color primary;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: primary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
                child: Text(data['tag'] as String, style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w800, color: primary)),
              ),
              if (data['hasVideo'] as bool)
                Row(
                  children: [
                    const Icon(Icons.play_circle_fill_rounded, size: 14, color: Color(0xFFF59E0B)),
                    const SizedBox(width: 4),
                    Text(data['videoDuration'] as String, style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w700, color: const Color(0xFFF59E0B))),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(data['quote'] as String, style: GoogleFonts.inter(fontSize: 13, height: 1.5, fontStyle: FontStyle.italic, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
          const SizedBox(height: 20),
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: primary.withValues(alpha: 0.2),
                child: const Icon(Icons.verified_user_rounded, size: 18, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(data['name'] as String, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                    Text(data['role'] as String, style: GoogleFonts.inter(fontSize: 10, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Trust & Credibility Anchor 4: Media Mentions & Security Accreditations
// ─────────────────────────────────────────────────────────────────────────────
class _TrustAccreditationStrip extends StatelessWidget {
  const _TrustAccreditationStrip({required this.isDark, required this.primary});
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    final mediaPlaceholders = [
      '[Kingdom Leadership Review]',
      '[Marketplace Faith Journal]',
      '[Executive Ministry Digest]',
      '[Global Mastermind Press]',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0E0B18) : const Color(0xFFF1F5F9),
        border: Border.symmetric(horizontal: BorderSide(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              Text(
                'RECOGNIZED IN LEADING PUBLICATIONS & MEDIA',
                style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.2, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 24,
                runSpacing: 12,
                children: mediaPlaceholders.map((media) => Text(
                  media,
                  style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onSurfaceDark.withValues(alpha: 0.8) : AppTheme.onSurfaceLight.withValues(alpha: 0.8)),
                )).toList(),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shield_outlined, size: 16, color: Color(0xFF34D399)),
                  const SizedBox(width: 6),
                  Text(
                    '100% Confidential Masterminds • 256-bit SSL Paystack Encrypted Checkout • Money-Back Satisfaction Guarantee',
                    style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
                    textAlign: TextAlign.center,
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
// Interactive Community Product-In-Action Showcase
// ─────────────────────────────────────────────────────────────────────────────
class _CommunityShowcaseSection extends StatefulWidget {
  const _CommunityShowcaseSection({required this.isDark, required this.primary, required this.isDesktop});
  final bool isDark;
  final Color primary;
  final bool isDesktop;

  @override
  State<_CommunityShowcaseSection> createState() => _CommunityShowcaseSectionState();
}

class _CommunityShowcaseSectionState extends State<_CommunityShowcaseSection> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: widget.primary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
                child: Text('PRODUCT IN ACTION', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w800, color: widget.primary, letterSpacing: 0.8)),
              ),
              const SizedBox(height: 8),
              Text(
                'Experience the ElitesCircle Community Ecosystem',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: widget.isDesktop ? 34 : 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                  color: widget.isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'No generic social media noise. A confidential, high-trust digital sanctuary for Kingdom leaders.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(fontSize: 14, color: widget.isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight),
              ),
              const SizedBox(height: 28),

              // Interactive Tab Selector
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  _tabChip('🔥 Live Activity Feed', 0),
                  _tabChip('💬 Mastermind Discussions', 1),
                  _tabChip('🙏 Prayer Agreement Wall', 2),
                  _tabChip('📹 Upcoming Live Studios', 3),
                ],
              ),

              const SizedBox(height: 28),

              // Main Live UI Preview Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: widget.isDark ? const Color(0xFF0F0B1E) : Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  border: Border.all(color: widget.isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
                  boxShadow: [
                    BoxShadow(
                      color: widget.primary.withValues(alpha: widget.isDark ? 0.2 : 0.06),
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _buildActiveTabContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabChip(String title, int index) {
    final isSelected = _selectedTab == index;
    return InkWell(
      onTap: () => setState(() => _selectedTab = index),
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? widget.primary : (widget.isDark ? AppTheme.surfaceDark : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(color: isSelected ? widget.primary : (widget.isDark ? AppTheme.dividerDark : AppTheme.dividerLight)),
        ),
        child: Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : (widget.isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
          ),
        ),
      ),
    );
  }

  Widget _buildActiveTabContent() {
    switch (_selectedTab) {
      case 0:
        return _buildActivityFeedUI();
      case 1:
        return _buildDiscussionsUI();
      case 2:
        return _buildPrayerWallUI();
      case 3:
        return _buildLiveCohortsUI();
      default:
        return _buildActivityFeedUI();
    }
  }

  // UI Tab 0: Activity Feed
  Widget _buildActivityFeedUI() {
    final activities = [
      {'user': 'Pastor David K.', 'role': 'Senior Pastor, Lagos', 'action': 'joined Covenant Economics Mastermind Cohort', 'time': '2 mins ago', 'icon': Icons.school_rounded, 'color': const Color(0xFF34D399)},
      {'user': 'Dr. Emmanuel Vance', 'role': 'Faculty Lead', 'action': 'published new executive briefing: "Governance in Times of Shift"', 'time': '15 mins ago', 'icon': Icons.menu_book_rounded, 'color': widget.primary},
      {'user': 'Grace M., CEO', 'role': 'Marketplace Fellow', 'action': 'requested prayer: "Wisdom for Board Governance Expansion"', 'time': '34 mins ago', 'icon': Icons.volunteer_activism_rounded, 'color': const Color(0xFFF59E0B)},
      {'user': 'Elder Samuel O.', 'role': 'Executive Scholar', 'action': 'completed Module 4: "Prophetic Ethics & Capital Stewardship"', 'time': '1 hour ago', 'icon': Icons.verified_rounded, 'color': const Color(0xFF60A5FA)},
    ];

    return Column(
      key: const ValueKey(0),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF34D399), shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Text('LIVE COMMUNITY ACTIVITY FEED', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w800, color: widget.primary, letterSpacing: 0.8)),
              ],
            ),
            Text('Updating Real-Time', style: GoogleFonts.inter(fontSize: 10, color: widget.isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
          ],
        ),
        const SizedBox(height: 16),
        ...activities.map((a) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: widget.isDark ? AppTheme.surfaceDark : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: widget.isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: (a['color'] as Color).withValues(alpha: 0.2),
                child: Icon(a['icon'] as IconData, size: 14, color: a['color'] as Color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: GoogleFonts.inter(fontSize: 12, color: widget.isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
                        children: [
                          TextSpan(text: '${a['user']} ', style: const TextStyle(fontWeight: FontWeight.w700)),
                          TextSpan(text: '${a['action']}'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text('${a['role']} • ${a['time']}', style: GoogleFonts.inter(fontSize: 10, color: widget.isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                  ],
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }

  // UI Tab 1: Mastermind Discussions
  Widget _buildDiscussionsUI() {
    return Column(
      key: const ValueKey(1),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('PRIVATE MASTERMIND DISCUSSIONS', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w800, color: widget.primary, letterSpacing: 0.8)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: const Color(0xFF34D399).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
              child: Text('CONFIDENTIAL ROOMS', style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w800, color: const Color(0xFF34D399))),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.isDark ? AppTheme.surfaceDark : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: widget.isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(radius: 14, backgroundColor: Color(0xFF7C3AED), child: Text('E', style: TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold))),
                  const SizedBox(width: 10),
                  Text('Dr. Emmanuel Vance', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: widget.isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: widget.primary.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(4)),
                    child: Text('FACULTY LEAD', style: GoogleFonts.inter(fontSize: 8, fontWeight: FontWeight.w800, color: widget.primary)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'How are senior executives navigating board alignment when introducing covenant ethical frameworks? Let\'s discuss case studies from Q3.',
                style: GoogleFonts.inter(fontSize: 13, height: 1.4, fontWeight: FontWeight.w600, color: widget.isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.chat_bubble_outline_rounded, size: 14, color: Color(0xFF60A5FA)),
                  const SizedBox(width: 4),
                  Text('28 Executive Replies', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF60A5FA))),
                  const SizedBox(width: 16),
                  const Icon(Icons.thumb_up_alt_outlined, size: 14, color: Color(0xFFF59E0B)),
                  const SizedBox(width: 4),
                  Text('42 Insights Endorsed', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFFF59E0B))),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // UI Tab 2: Prayer Wall
  Widget _buildPrayerWallUI() {
    return Column(
      key: const ValueKey(2),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('24/7 GLOBAL PRAYER AGREEMENT WALL', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w800, color: widget.primary, letterSpacing: 0.8)),
            Text('1,840 Prayers Lifted Today', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: const Color(0xFFF59E0B))),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.isDark ? AppTheme.surfaceDark : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: widget.isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(radius: 14, backgroundColor: Color(0xFFF59E0B), child: Icon(Icons.shield_rounded, size: 14, color: Colors.white)),
                      const SizedBox(width: 10),
                      Text('Verified Executive Member', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: widget.isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: const Color(0xFF34D399).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
                    child: Text('ANONYMOUS PRAYER', style: GoogleFonts.inter(fontSize: 8, fontWeight: FontWeight.w800, color: const Color(0xFF34D399))),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '"Standing in faith for divine wisdom during complex organizational restructuring. Asking for grace to shepherd 400+ employees with honor."',
                style: GoogleFonts.inter(fontSize: 13, height: 1.4, fontStyle: FontStyle.italic, color: widget.isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      textStyle: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                    icon: const Icon(Icons.volunteer_activism_rounded, size: 14),
                    label: const Text('I Stand in Agreement (142)'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // UI Tab 3: Live Cohorts & Studios
  Widget _buildLiveCohortsUI() {
    return Column(
      key: const ValueKey(3),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('UPCOMING LIVE STRATEGY STUDIOS', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w800, color: widget.primary, letterSpacing: 0.8)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: widget.primary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
              child: Text('⚡ BUILT-IN JITSI WEBRTC', style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w800, color: widget.primary)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.isDark ? AppTheme.surfaceDark : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: widget.isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: widget.primary.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.videocam_rounded, size: 24, color: widget.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Executive Leadership & Economics Cohort', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w800, color: widget.isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                    const SizedBox(height: 2),
                    Text('Host: Dr. Emmanuel Vance • 48 Scholars Registered', style: GoogleFonts.inter(fontSize: 11, color: widget.isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ECButton(
                label: 'Join Room',
                size: ECButtonSize.small,
                onPressed: () => context.push(RouteNames.signup),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
