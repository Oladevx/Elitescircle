import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';

/// About screen for ElitesCircle — Christian discipleship & mentorship.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: Text('About ElitesCircle', style: GoogleFonts.fraunces(fontWeight: FontWeight.w700, fontSize: 16)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Header
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset('assets/images/logo.png', width: 48, height: 48, fit: BoxFit.cover),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Grow in Faith, Leadership & Service',
                            style: GoogleFonts.fraunces(fontSize: isDesktop ? 24 : 20, fontWeight: FontWeight.w800,
                              color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                          Text('Equipping Christians, pastors & ministry leaders worldwide',
                            style: GoogleFonts.manrope(fontSize: 13, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 24),

                // Core Mission
                Text('Our Mission', style: GoogleFonts.fraunces(fontSize: 20, fontWeight: FontWeight.w800, color: primary)),
                const SizedBox(height: 10),
                Text(
                  'ElitesCircle connects Christians with verified mentors through structured discipleship cohorts, live teaching sessions, and prayer support.',
                  style: GoogleFonts.manrope(fontSize: 14, height: 1.6, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
                ),
                const SizedBox(height: 28),

                // Core Pillars
                Text('What We Offer', style: GoogleFonts.fraunces(fontSize: 20, fontWeight: FontWeight.w800, color: primary)),
                const SizedBox(height: 14),

                _AboutPillarTile(
                  title: '1. Mentorship & Pastoral Care',
                  desc: 'A supportive, private space for believers to receive counsel, encouragement, and spiritual direction.',
                  icon: Icons.volunteer_activism_rounded,
                  color: primary,
                  isDark: isDark,
                ),
                _AboutPillarTile(
                  title: '2. Biblical Stewardship & Wisdom',
                  desc: 'Practical, scriptural guidance for faith, career, family, and leadership.',
                  icon: Icons.account_balance_rounded,
                  color: const Color(0xFFB45309),
                  isDark: isDark,
                ),
                _AboutPillarTile(
                  title: '3. Structured Cohort Learning',
                  desc: 'Multi-week programs with weekly live meetings, assignments, and mentor feedback.',
                  icon: Icons.groups_rounded,
                  color: const Color(0xFF34D399),
                  isDark: isDark,
                ),
                _AboutPillarTile(
                  title: '4. Prayer Wall & Fellowship',
                  desc: 'A dedicated space to share prayer requests with optional anonymity and pray for one another.',
                  icon: Icons.auto_awesome_rounded,
                  color: const Color(0xFF8B5CF6),
                  isDark: isDark,
                ),

                const SizedBox(height: 32),

                // Mentor Verification — how trust is earned on the platform
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('How Mentors Are Verified', style: GoogleFonts.fraunces(fontSize: 18, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                      const SizedBox(height: 6),
                      Text(
                        'Every mentor application is reviewed by our team before their profile goes public. Verified mentors can then publish programs, host live sessions, and accept students.',
                        style: GoogleFonts.manrope(fontSize: 12, height: 1.6, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _VerificationStep(icon: Icons.fact_check_rounded, label: 'Application & references reviewed', isDark: isDark, primary: primary),
                          const SizedBox(width: 16),
                          _VerificationStep(icon: Icons.verified_rounded, label: 'Manual approval & verified badge', isDark: isDark, primary: primary),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 36),

                // CTA Banner
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      const Color(0xFF7C3AED).withValues(alpha: isDark ? 0.25 : 0.08),
                      const Color(0xFFB45309).withValues(alpha: isDark ? 0.12 : 0.04),
                    ]),
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(color: primary.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Join Our Christian Mentorship Community', style: GoogleFonts.fraunces(fontSize: 18, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                            const SizedBox(height: 4),
                            Text('Join free as a disciple or apply to mentor others.', style: GoogleFonts.manrope(fontSize: 13, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      ECButton(
                        label: 'Get Started',
                        size: ECButtonSize.large,
                        onPressed: () => context.go(RouteNames.signup),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AboutPillarTile extends StatelessWidget {
  const _AboutPillarTile({required this.title, required this.desc, required this.icon, required this.color, required this.isDark});
  final String title;
  final String desc;
  final IconData icon;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(AppRadius.md)),
            child: Icon(icon, size: 22, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.fraunces(fontSize: 15, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                const SizedBox(height: 4),
                Text(desc, style: GoogleFonts.manrope(fontSize: 13, height: 1.5, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VerificationStep extends StatelessWidget {
  const _VerificationStep({required this.icon, required this.label, required this.isDark, required this.primary});
  final IconData icon;
  final String label;
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: primary.withValues(alpha: 0.2),
            child: Icon(icon, size: 16, color: primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
