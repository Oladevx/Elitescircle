import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';

/// World-Class Dedicated Pricing Page for ElitesCircle
/// Features $9/mo Scholar Tier and $29/mo Mastermind Fellow Tier.
class PublicPricingScreen extends StatefulWidget {
  const PublicPricingScreen({super.key});

  @override
  State<PublicPricingScreen> createState() => _PublicPricingScreenState();
}

class _PublicPricingScreenState extends State<PublicPricingScreen> {
  bool _isAnnual = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: Text('Membership & Pricing', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 16)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: isDark ? 0.18 : 0.08),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(color: primary.withValues(alpha: 0.3)),
                  ),
                  child: Text('TRANSPARENT KINGDOM INVESTMENT',
                    style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: primary, letterSpacing: 0.8)),
                ),
                const SizedBox(height: 16),
                Text(
                  'Accessible Pricing for Every Leader',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: isDesktop ? 36 : 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                    color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Empowering pastors, ministry executives, and marketplace leaders at every stage of growth.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(fontSize: 14, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight),
                ),
                const SizedBox(height: 28),

                // Annual vs Monthly Toggle
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _TogglePill(label: 'Monthly Billing', isSelected: !_isAnnual, onTap: () => setState(() => _isAnnual = false)),
                      _TogglePill(label: 'Annual Billing (Save 20%)', isSelected: _isAnnual, onTap: () => setState(() => _isAnnual = true)),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // Pricing Cards Row
                LayoutBuilder(
                  builder: (context, constraints) {
                    return isDesktop
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _PricingCard(
                                  title: 'Kingdom Scholar',
                                  subtitle: 'Ideal for pastors, ministry leaders, and Christian entrepreneurs starting their mentorship journey.',
                                  price: _isAnnual ? '\$90' : '\$9',
                                  period: _isAnnual ? '/year' : '/month',
                                  monthlyEquivalent: _isAnnual ? 'Equivalent to \$7.50/mo' : null,
                                  isPopular: false,
                                  isDark: isDark,
                                  primary: primary,
                                  features: const [
                                    'Full access to 40+ Mastermind & Leadership Courses',
                                    'Weekly Live Strategy Broadcasts & Q&As',
                                    'AI Study Companion (Summaries & Practice Quizzes)',
                                    '24/7 Global Prayer Wall & Intercessory Support',
                                    'Verified Course Completion Certificates',
                                    'Community Feed & Discussion Circles',
                                  ],
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: _PricingCard(
                                  title: 'Executive Fellow',
                                  subtitle: 'For senior pastors, business owners, and executive leaders seeking dedicated 1-on-1 advisory.',
                                  price: _isAnnual ? '\$290' : '\$29',
                                  period: _isAnnual ? '/year' : '/month',
                                  monthlyEquivalent: _isAnnual ? 'Equivalent to \$24.10/mo' : null,
                                  isPopular: true,
                                  isDark: isDark,
                                  primary: primary,
                                  features: const [
                                    'Everything in Kingdom Scholar Tier',
                                    '2x Monthly 1-on-1 Advisory Sessions with Vetted Mentors',
                                    'Private Senior Pastor & Business Owner Circle',
                                    'Priority Verification & Direct Support',
                                    'Early Access to Live Leadership Gatherings & Retreats',
                                    'Direct Intercessory Care & Prayer Support',
                                  ],
                                ),
                              ),
                            ],
                          )
                        : Column(
                            children: [
                              _PricingCard(
                                title: 'Kingdom Scholar',
                                subtitle: 'Ideal for pastors, ministry leaders, and Christian entrepreneurs starting their mentorship journey.',
                                price: _isAnnual ? '\$90' : '\$9',
                                period: _isAnnual ? '/year' : '/month',
                                monthlyEquivalent: _isAnnual ? 'Equivalent to \$7.50/mo' : null,
                                isPopular: false,
                                isDark: isDark,
                                primary: primary,
                                features: const [
                                  'Full access to 40+ Mastermind & Leadership Courses',
                                  'Weekly Live Strategy Broadcasts & Q&As',
                                  'AI Study Companion (Summaries & Practice Quizzes)',
                                  '24/7 Global Prayer Wall & Intercessory Support',
                                  'Verified Course Completion Certificates',
                                  'Community Feed & Discussion Circles',
                                ],
                              ),
                              const SizedBox(height: 20),
                              _PricingCard(
                                title: 'Executive Fellow',
                                subtitle: 'For senior pastors, business owners, and executive leaders seeking dedicated 1-on-1 advisory.',
                                price: _isAnnual ? '\$290' : '\$29',
                                period: _isAnnual ? '/year' : '/month',
                                monthlyEquivalent: _isAnnual ? 'Equivalent to \$24.10/mo' : null,
                                isPopular: true,
                                isDark: isDark,
                                primary: primary,
                                features: const [
                                  'Everything in Kingdom Scholar Tier',
                                  '2x Monthly 1-on-1 Advisory Sessions with Vetted Mentors',
                                  'Private Senior Pastor & Business Owner Circle',
                                  'Priority Verification & Direct Support',
                                  'Early Access to Live Leadership Gatherings & Retreats',
                                  'Direct Intercessory Care & Prayer Support',
                                ],
                              ),
                            ],
                          );
                  },
                ),

                const SizedBox(height: 48),

                // SSL Security & Paystack Guarantee Banner
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(gradient: AppGradients.kingdomGold, borderRadius: BorderRadius.circular(AppRadius.md)),
                        child: const Icon(Icons.shield_rounded, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('256-Bit SSL Paystack Encrypted Checkout', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                            Text('Supports Card, Bank Transfer, USSD, and Mobile Money. 14-day full refund guarantee.', style: GoogleFonts.inter(fontSize: 12, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                          ],
                        ),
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

class _TogglePill extends StatelessWidget {
  const _TogglePill({required this.label, required this.isSelected, required this.onTap});
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF7C3AED) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Text(label, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: isSelected ? Colors.white : (isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight))),
      ),
    );
  }
}

class _PricingCard extends StatelessWidget {
  const _PricingCard({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.period,
    this.monthlyEquivalent,
    required this.isPopular,
    required this.isDark,
    required this.primary,
    required this.features,
  });

  final String title;
  final String subtitle;
  final String price;
  final String period;
  final String? monthlyEquivalent;
  final bool isPopular;
  final bool isDark;
  final Color primary;
  final List<String> features;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: isPopular ? primary.withValues(alpha: isDark ? 0.16 : 0.06) : (isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: isPopular ? primary : (isDark ? AppTheme.dividerDark : AppTheme.dividerLight), width: isPopular ? 2 : 1),
        boxShadow: isPopular ? [BoxShadow(color: primary.withValues(alpha: 0.2), blurRadius: 24, offset: const Offset(0, 8))] : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isPopular)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(gradient: AppGradients.kingdomGold, borderRadius: BorderRadius.circular(4)),
              child: Text('MOST POPULAR FOR PASTORS & EXECUTIVES', style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.white)),
            ),
          Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
          const SizedBox(height: 6),
          Text(subtitle, style: GoogleFonts.inter(fontSize: 12, height: 1.4, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(price, style: GoogleFonts.plusJakartaSans(fontSize: 42, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
              Text(period, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
            ],
          ),
          if (monthlyEquivalent != null) ...[
            const SizedBox(height: 2),
            Text(monthlyEquivalent!, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFF34D399))),
          ],
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 16),
          ...features.map((f) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_circle_rounded, size: 16, color: primary),
                const SizedBox(width: 10),
                Expanded(child: Text(f, style: GoogleFonts.inter(fontSize: 13, height: 1.4, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight))),
              ],
            ),
          )),
          const SizedBox(height: 24),
          ECButton(
            label: 'Get Started Now',
            fullWidth: true,
            size: ECButtonSize.large,
            variant: isPopular ? ECButtonVariant.primary : ECButtonVariant.secondary,
            onPressed: () => context.push(RouteNames.signup),
          ),
        ],
      ),
    );
  }
}
