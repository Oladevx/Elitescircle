import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';

/// Public pricing page for ElitesCircle — students join free, mentors choose a plan.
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
          title: Text('Pricing', style: GoogleFonts.fraunces(fontWeight: FontWeight.w700, fontSize: 16)),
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
                  child: Text('SIMPLE, TRANSPARENT MEMBERSHIP',
                    style: GoogleFonts.manrope(fontSize: 10, fontWeight: FontWeight.w700, color: primary, letterSpacing: 0.8)),
                ),
                const SizedBox(height: 16),
                Text(
                  'For Mentors Who Want to Multiply Their Impact',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.fraunces(
                    fontSize: isDesktop ? 36 : 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                    color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Students join, learn, and pray for free. They only pay when enrolling in a paid cohort or booking a mentor session. Mentors choose a plan to create programs and earn.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.manrope(fontSize: 14, height: 1.5, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight),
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
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      _TogglePill(label: 'Monthly Billing', isSelected: !_isAnnual, onTap: () => setState(() => _isAnnual = false)),
                      _TogglePill(label: 'Annual — 2 Months Free', isSelected: _isAnnual, onTap: () => setState(() => _isAnnual = true)),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                LayoutBuilder(
                  builder: (context, constraints) {
                    return isDesktop
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _PricingCard(
                                  title: 'Seed Mentor',
                                  subtitle: 'Start discipling at zero cost. One active cohort, live rooms, and prayer wall.',
                                  price: 'Free',
                                  period: '',
                                  monthlyEquivalent: null,
                                  isPopular: false,
                                  isDark: isDark,
                                  primary: primary,
                                  features: const [
                                    'Verified mentor profile',
                                    '1 active cohort (up to 15 disciples)',
                                    'Host HD live sessions',
                                    'Prayer wall & community',
                                    'Direct student enrollment',
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _PricingCard(
                                  title: 'Kingdom Builder',
                                  subtitle: 'For active pastors and ministry teachers building multiple discipleship cohorts.',
                                  price: _isAnnual ? '\$90' : '\$9',
                                  period: _isAnnual ? '/year' : '/month',
                                  monthlyEquivalent: _isAnnual ? 'Equivalent to \$7.50/mo' : null,
                                  isPopular: true,
                                  isDark: isDark,
                                  primary: primary,
                                  features: const [
                                    'Everything in Seed',
                                    'Up to 5 active cohorts',
                                    'Unlimited enrolled disciples',
                                    'Session recording archives',
                                    'Priority verification review',
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _PricingCard(
                                  title: 'Ministry Leader',
                                  subtitle: 'For churches, ministries, and networks running multiple tracks and leaders.',
                                  price: _isAnnual ? '\$190' : '\$19',
                                  period: _isAnnual ? '/year' : '/month',
                                  monthlyEquivalent: _isAnnual ? 'Equivalent to \$15.83/mo' : null,
                                  isPopular: false,
                                  isDark: isDark,
                                  primary: primary,
                                  features: const [
                                    'Everything in Kingdom Builder',
                                    'Unlimited active cohorts',
                                    'Multi-leader team access',
                                    'Custom discipleship certificates',
                                    'Dedicated priority support',
                                  ],
                                ),
                              ),
                            ],
                          )
                        : Column(
                            children: [
                              _PricingCard(
                                title: 'Mentor Starter',
                                subtitle: 'Start mentoring at no cost. One active program, live sessions, and everything you need to begin.',
                                price: 'Free',
                                period: '',
                                monthlyEquivalent: null,
                                isPopular: false,
                                isDark: isDark,
                                primary: primary,
                                features: const [
                                  'Public mentor profile',
                                  '1 active program/cohort',
                                  'Host live sessions',
                                  'Basic analytics',
                                  'Receive student payments',
                                ],
                              ),
                              const SizedBox(height: 20),
                              _PricingCard(
                                title: 'Mentor Premium',
                                subtitle: 'For growing mentors ready to run more programs, sell resources, and host events.',
                                price: _isAnnual ? '\$90' : '\$9',
                                period: _isAnnual ? '/year' : '/month',
                                monthlyEquivalent: _isAnnual ? 'Equivalent to \$7.50/mo' : null,
                                isPopular: true,
                                isDark: isDark,
                                primary: primary,
                                features: const [
                                  'Everything in Starter',
                                  'Up to 10 active programs',
                                  'Digital store & products',
                                  'Host paid events',
                                  'Advanced analytics',
                                ],
                              ),
                              const SizedBox(height: 20),
                              _PricingCard(
                                title: 'Mentor Pro',
                                subtitle: 'For ministries and organizations running multiple leaders and high-volume mentorship.',
                                price: _isAnnual ? '\$190' : '\$19',
                                period: _isAnnual ? '/year' : '/month',
                                monthlyEquivalent: _isAnnual ? 'Equivalent to \$15.83/mo' : null,
                                isPopular: false,
                                isDark: isDark,
                                primary: primary,
                                features: const [
                                  'Everything in Premium',
                                  'Unlimited active programs',
                                  'Multi-leader ministry team',
                                  'Priority verification',
                                  'Dedicated support',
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
                            Text('Secure Hosted Checkout', style: GoogleFonts.fraunces(fontSize: 14, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                            Text('Payments run on PCI-compliant providers (Paystack / Stripe) with card, bank transfer, USSD, and mobile money support. 14-day refund guarantee — see Terms.', style: GoogleFonts.manrope(fontSize: 12, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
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
        child: Text(label, style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700, color: isSelected ? Colors.white : (isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight))),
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
              child: Text('MOST POPULAR', style: GoogleFonts.manrope(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.white)),
            ),
          Text(title, style: GoogleFonts.fraunces(fontSize: 22, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
          const SizedBox(height: 6),
          Text(subtitle, style: GoogleFonts.manrope(fontSize: 12, height: 1.4, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(price, style: GoogleFonts.fraunces(fontSize: 42, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
              if (period.isNotEmpty) ...[
                const SizedBox(width: 4),
                Text(period, style: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w600, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
              ],
            ],
          ),
          if (monthlyEquivalent != null) ...[
            const SizedBox(height: 2),
            Text(monthlyEquivalent!, style: GoogleFonts.manrope(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFF34D399))),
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
                Expanded(child: Text(f, style: GoogleFonts.manrope(fontSize: 13, height: 1.4, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight))),
              ],
            ),
          )),
          const SizedBox(height: 24),
          ECButton(
            label: 'Get Started Now',
            fullWidth: true,
            size: ECButtonSize.large,
            variant: isPopular ? ECButtonVariant.primary : ECButtonVariant.secondary,
            onPressed: () => context.go(RouteNames.signup),
          ),
        ],
      ),
    );
  }
}
