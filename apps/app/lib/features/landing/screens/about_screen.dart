import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';

/// World-Class Executive & Pastoral About Screen for ElitesCircle
/// Designed specifically for Pastors, Christian Executives, and Marketplace Ministers.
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
        title: Text('About ElitesCircle', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 16)),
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
                          Text('Where Faith Meets Strategic Execution',
                            style: GoogleFonts.plusJakartaSans(fontSize: isDesktop ? 24 : 20, fontWeight: FontWeight.w800,
                              color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                          Text('Empowering Pastors, Christian Executives & Kingdom Founders Globally',
                            style: GoogleFonts.inter(fontSize: 13, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 24),

                // Core Mission for Christian Leaders
                Text('Equipping Pastors & Marketplace Leaders', style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w800, color: primary)),
                const SizedBox(height: 10),
                Text(
                  'ElitesCircle was created to bridge the gap between spiritual vision and high-performance execution. Pastors and Christian executives carry immense responsibilities—leading congregations, steering enterprise boards, navigating economic shifts, and guarding spiritual integrity.',
                  style: GoogleFonts.inter(fontSize: 14, height: 1.6, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
                ),
                const SizedBox(height: 12),
                Text(
                  'We provide senior pastors, executive directors, marketplace ministers, and Kingdom founders with an elite advisory network, verified peer masterminds, live video strategy rooms, and intercessory support.',
                  style: GoogleFonts.inter(fontSize: 14, height: 1.6, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
                ),
                const SizedBox(height: 32),

                // 4 Strategic Pillars for Christian Leaders
                Text('Four Pillars of Kingdom Leadership', style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w800, color: primary)),
                const SizedBox(height: 14),

                _AboutPillarTile(
                  title: '1. Pastoral & Executive Care',
                  desc: 'A confidential, safe haven for senior pastors and C-suite leaders to receive strategic wisdom, mental clarity, and spiritual refreshment without public vulnerability.',
                  icon: Icons.volunteer_activism_rounded,
                  color: primary,
                  isDark: isDark,
                ),
                _AboutPillarTile(
                  title: '2. Marketplace Anointing & Economics',
                  desc: 'Biblical stewardship, ethical wealth creation, enterprise governance, and kingdom capital allocation designed to fund community transformational projects.',
                  icon: Icons.account_balance_rounded,
                  color: const Color(0xFFB45309),
                  isDark: isDark,
                ),
                _AboutPillarTile(
                  title: '3. Verified Peer Mastermind Cohorts',
                  desc: 'Exclusive, vetted mastermind circles connecting pastors with seasoned Christian CEOs and founders for collaborative advisory and strategic accountability.',
                  icon: Icons.groups_rounded,
                  color: const Color(0xFF34D399),
                  isDark: isDark,
                ),
                _AboutPillarTile(
                  title: '4. 24/7 Global Intercessory Network',
                  desc: 'A platform-wide prayer wall where Christian leaders post prayer intents with optional anonymity, standing together in agreement across timezones.',
                  icon: Icons.auto_awesome_rounded,
                  color: const Color(0xFF8B5CF6),
                  isDark: isDark,
                ),

                const SizedBox(height: 32),

                // Leadership & Advisory Council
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
                      Text('Faculty & Advisory Council', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                      const SizedBox(height: 6),
                      Text('Guarded by seasoned senior pastors, corporate directors, and theological scholars.', style: GoogleFonts.inter(fontSize: 12, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _CouncilAvatar(initial: 'E', name: 'Dr. Emmanuel Vance', role: 'Senior Pastor & Executive Chair', isDark: isDark, primary: primary),
                          const SizedBox(width: 16),
                          _CouncilAvatar(initial: 'H', name: 'Pastor Hannah Wright', role: 'Kingdom Economics Dean', isDark: isDark, primary: primary),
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
                            Text('Join 2,400+ Christian Pastors & Leaders', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                            const SizedBox(height: 4),
                            Text('Access 40+ Masterminds starting at just \$9/month.', style: GoogleFonts.inter(fontSize: 13, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      ECButton(
                        label: 'Get Started',
                        size: ECButtonSize.large,
                        onPressed: () => Navigator.pop(context),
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
                Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                const SizedBox(height: 4),
                Text(desc, style: GoogleFonts.inter(fontSize: 13, height: 1.5, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CouncilAvatar extends StatelessWidget {
  const _CouncilAvatar({required this.initial, required this.name, required this.role, required this.isDark, required this.primary});
  final String initial;
  final String name;
  final String role;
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
            child: Text(initial, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, color: primary)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(role, style: GoogleFonts.inter(fontSize: 10, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
