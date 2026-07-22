import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/core/widgets/animated_gradient_background.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _heroController;
  late AnimationController _statsController;
  late Animation<double> _heroFade;
  late Animation<Offset> _heroSlide;
  late Animation<double> _statsFade;

  @override
  void initState() {
    super.initState();
    _heroController = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _statsController = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

    _heroFade = CurvedAnimation(parent: _heroController, curve: Curves.easeOut);
    _heroSlide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _heroController, curve: Curves.easeOut));
    _statsFade = CurvedAnimation(parent: _statsController, curve: Curves.easeOut);

    _heroController.forward();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _statsController.forward();
    });
  }

  @override
  void dispose() {
    _heroController.dispose();
    _statsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: AppTheme.deepNavy,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHero(isDesktop),
            _buildStatsBar(isDesktop),
            _buildFeatureSection(isDesktop),
            _buildHowItWorks(isDesktop),
            _buildTestimonials(isDesktop),
            _buildFinalCTA(isDesktop),
            _buildFooter(isDesktop),
          ],
        ),
      ),
    );
  }

  // ─── Hero Section ──────────────────────────────────────────────────────
  Widget _buildHero(bool isDesktop) {
    return Stack(
      children: [
        // Animated gradient background
        Positioned.fill(
          child: AnimatedGradientBackground(
            gradientColors: const [Color(0xFF0D1F40), Color(0xFF07101F), Color(0xFF060D1A)],
            child: const SizedBox.expand(),
          ),
        ),
        // Content on top
        Container(
          constraints: BoxConstraints(minHeight: isDesktop ? 620 : 480),
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 80 : 24,
            vertical: isDesktop ? 80 : 60,
          ),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 900),
              child: FadeTransition(
                opacity: _heroFade,
                child: SlideTransition(
                  position: _heroSlide,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Badge pill
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.primaryGold.withOpacity(0.2),
                              AppTheme.primaryGold.withOpacity(0.08),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: AppTheme.primaryGold.withOpacity(0.45)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.verified, color: AppTheme.primaryGold, size: 15),
                            const SizedBox(width: 8),
                            Text(
                              'APOSTOLIC & PROPHETIC MENTORSHIPS',
                              style: GoogleFonts.outfit(
                                color: AppTheme.primaryGold,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      Text(
                        'Your Kingdom\nMentorship Journey\nStarts Here.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(
                          fontSize: isDesktop ? 58 : 38,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textLight,
                          height: 1.08,
                          letterSpacing: -1.5,
                        ),
                      ),

                      const SizedBox(height: 24),

                      Text(
                        'Connect with verified Apostles, Pastors & Ministry Leaders for transformative cohort programs, 1-on-1 consultations, and live prophetic masterclasses.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          color: AppTheme.textMuted,
                          fontSize: isDesktop ? 18 : 15,
                          height: 1.7,
                        ),
                      ),

                      const SizedBox(height: 40),

                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 16,
                        runSpacing: 12,
                        children: [
                          _GoldButton(
                            label: 'Browse Programs',
                            icon: Icons.explore,
                            onTap: () => context.go('/discovery'),
                            large: isDesktop,
                          ),
                          _OutlineButton(
                            label: 'Become a Mentor',
                            icon: Icons.stars_rounded,
                            onTap: () => context.go('/mentor/apply'),
                            large: isDesktop,
                          ),
                        ],
                      ),

                      const SizedBox(height: 36),

                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 20,
                        runSpacing: 10,
                        children: [
                          _socialProofItem(Icons.shield_outlined, 'Verified Mentors Only'),
                          _socialProofItem(Icons.workspace_premium_outlined, 'Official Certificates'),
                          _socialProofItem(Icons.lock_outlined, 'Secure Payments'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _socialProofItem(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppTheme.primaryGold.withOpacity(0.8), size: 16),
        const SizedBox(width: 6),
        Text(label, style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 13)),
      ],
    );
  }

  // ─── Stats Bar ────────────────────────────────────────────────────────
  Widget _buildStatsBar(bool isDesktop) {
    return FadeTransition(
      opacity: _statsFade,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardNavy,
          border: const Border.symmetric(
            horizontal: BorderSide(color: AppTheme.glassBorder, width: 1),
          ),
        ),
        padding: EdgeInsets.symmetric(vertical: 32, horizontal: isDesktop ? 80 : 20),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Wrap(
              alignment: WrapAlignment.spaceEvenly,
              spacing: 32,
              runSpacing: 24,
              children: [
                _StatItem(value: '500+', label: 'Verified Mentors', icon: Icons.person_pin_circle),
                _StatItem(value: '10K+', label: 'Kingdom Disciples', icon: Icons.groups),
                _StatItem(value: '25K+', label: 'Certificates Issued', icon: Icons.workspace_premium),
                _StatItem(value: '120+', label: 'Active Programs', icon: Icons.menu_book),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Feature Cards ───────────────────────────────────────────────────
  Widget _buildFeatureSection(bool isDesktop) {
    final features = [
      _Feature(
        icon: Icons.verified_user,
        gradient: const LinearGradient(colors: [Color(0xFFD4AF37), Color(0xFFA67C00)]),
        title: 'Verified Mentors',
        description: 'Every mentor is vetted and verified by our apostolic leadership team before being listed.',
      ),
      _Feature(
        icon: Icons.live_tv,
        gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)]),
        title: 'Live Masterclasses',
        description: 'Join live prophetic teaching sessions and interactive Q&As with leading Kingdom ministers.',
      ),
      _Feature(
        icon: Icons.workspace_premium,
        gradient: const LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)]),
        title: 'Official Certificates',
        description: 'Earn blockchain-verifiable certificates of completion for every discipleship program.',
      ),
      _Feature(
        icon: Icons.groups,
        gradient: const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF059669)]),
        title: 'Cohort Community',
        description: 'Connect with fellow disciples in your cohort through discussion boards and prayer circles.',
      ),
      _Feature(
        icon: Icons.psychology,
        gradient: const LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFD97706)]),
        title: 'AI Disciple Assistant',
        description: 'Get scripture-based guidance, sermon summaries, and spiritual reflections powered by AI.',
      ),
      _Feature(
        icon: Icons.volunteer_activism,
        gradient: const LinearGradient(colors: [Color(0xFFEC4899), Color(0xFFBE185D)]),
        title: 'Prayer Altar',
        description: 'Submit and intercede for prayer requests in our global Kingdom prayer community 24/7.',
      ),
    ];

    return Container(
      padding: EdgeInsets.symmetric(vertical: 64, horizontal: isDesktop ? 80 : 20),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              _SectionLabel(label: 'PLATFORM FEATURES'),
              const SizedBox(height: 12),
              Text(
                'Everything You Need to\nGrow Your Kingdom Impact',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: isDesktop ? 38 : 28,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textLight,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 48),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isDesktop ? 3 : 1,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  childAspectRatio: isDesktop ? 1.05 : 1.8,
                ),
                itemCount: features.length,
                itemBuilder: (ctx, i) => _FeatureCard(feature: features[i]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── How It Works ─────────────────────────────────────────────────────
  Widget _buildHowItWorks(bool isDesktop) {
    final steps = [
      ('Create Account', 'Sign up with email or Google in under 60 seconds.', Icons.person_add_alt_1),
      ('Browse & Enroll', 'Discover mentorship programs that align with your calling.', Icons.explore),
      ('Learn & Grow', 'Attend live sessions, complete curriculum, and engage your cohort.', Icons.auto_stories),
      ('Get Certified', 'Earn verifiable Kingdom certificates to showcase your growth.', Icons.workspace_premium),
    ];

    return Container(
      padding: EdgeInsets.symmetric(vertical: 64, horizontal: isDesktop ? 80 : 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0C1829), Color(0xFF060D1A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            children: [
              _SectionLabel(label: 'HOW IT WORKS'),
              const SizedBox(height: 12),
              Text(
                'Your Path to Discipleship Excellence',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(fontSize: isDesktop ? 38 : 28, fontWeight: FontWeight.w800, color: AppTheme.textLight, height: 1.2),
              ),
              const SizedBox(height: 48),
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: steps.asMap().entries.map((e) {
                    return Expanded(
                      child: _HowItWorksStep(
                        step: e.key + 1,
                        title: e.value.$1,
                        description: e.value.$2,
                        icon: e.value.$3,
                        isLast: e.key == steps.length - 1,
                      ),
                    );
                  }).toList(),
                )
              else
                Column(
                  children: steps.asMap().entries.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: _HowItWorksStep(
                      step: e.key + 1,
                      title: e.value.$1,
                      description: e.value.$2,
                      icon: e.value.$3,
                      isLast: e.key == steps.length - 1,
                      horizontal: true,
                    ),
                  )).toList(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Testimonials ─────────────────────────────────────────────────────
  Widget _buildTestimonials(bool isDesktop) {
    final testimonials = [
      _Testimonial(
        name: 'Pastor Emmanuel O.',
        role: 'Senior Pastor, Lagos',
        text: 'ElitesCircle transformed how I disciple my congregation. The cohort system and certificates are extraordinary.',
        initials: 'EO',
      ),
      _Testimonial(
        name: 'Prophetess Grace K.',
        role: 'Prophetic Minister, Nairobi',
        text: 'I launched my prophetic school on ElitesCircle and enrolled 47 students in the first month. Incredible platform!',
        initials: 'GK',
      ),
      _Testimonial(
        name: 'Apostle David M.',
        role: 'Apostolic Leader, Accra',
        text: 'The live masterclass tools and AI assistant have completely elevated my discipleship ministry.',
        initials: 'DM',
      ),
    ];

    return Container(
      padding: EdgeInsets.symmetric(vertical: 64, horizontal: isDesktop ? 80 : 20),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              _SectionLabel(label: 'TESTIMONIALS'),
              const SizedBox(height: 12),
              Text(
                'Trusted by Kingdom Leaders\nAcross the Globe',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(fontSize: isDesktop ? 38 : 28, fontWeight: FontWeight.w800, color: AppTheme.textLight, height: 1.2),
              ),
              const SizedBox(height: 48),
              Wrap(
                spacing: 20,
                runSpacing: 20,
                children: testimonials.map((t) => SizedBox(
                  width: isDesktop ? (MediaQuery.of(context).size.width - 160 - 40) / 3 : double.infinity,
                  child: _TestimonialCard(testimonial: t),
                )).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Final CTA ────────────────────────────────────────────────────────
  Widget _buildFinalCTA(bool isDesktop) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: isDesktop ? 80 : 20, vertical: 32),
      padding: EdgeInsets.all(isDesktop ? 64 : 36),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A2F55), Color(0xFF0D1F40)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppTheme.glassBorderBright, width: 1),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: AppTheme.goldGradient,
              shape: BoxShape.circle,
              boxShadow: AppTheme.goldGlow,
            ),
            child: const Icon(Icons.auto_awesome, color: Colors.black, size: 30),
          ),
          const SizedBox(height: 20),
          Text(
            'Ready to Step Into Your Calling?',
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(fontSize: isDesktop ? 36 : 26, fontWeight: FontWeight.w800, color: AppTheme.textLight),
          ),
          const SizedBox(height: 12),
          Text(
            'Join thousands of disciples and mentors transforming their Kingdom impact.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 16, height: 1.6),
          ),
          const SizedBox(height: 32),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [
              _GoldButton(label: 'Get Started Free', icon: Icons.rocket_launch, onTap: () => context.go('/signup'), large: true),
              _OutlineButton(label: 'Explore Programs', icon: Icons.explore, onTap: () => context.go('/discovery'), large: true),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Footer ───────────────────────────────────────────────────────────
  Widget _buildFooter(bool isDesktop) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 40, horizontal: isDesktop ? 80 : 24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceNavy,
        border: const Border(top: BorderSide(color: AppTheme.glassBorder, width: 1)),
      ),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: AppTheme.goldGradient,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.auto_awesome, color: Colors.black, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Text('ElitesCircle', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
                    ],
                  ),
                  if (isDesktop)
                    Wrap(spacing: 24, children: [
                      _FooterLink('Programs', () => context.go('/discovery')),
                      _FooterLink('Events', () => context.go('/events')),
                      _FooterLink('Prayer', () => context.go('/prayer')),
                      _FooterLink('Store', () => context.go('/store')),
                      _FooterLink('Sign In', () => context.go('/login')),
                    ]),
                ],
              ),
              const SizedBox(height: 24),
              Divider(color: AppTheme.glassBorder.withOpacity(0.4)),
              const SizedBox(height: 16),
              Text(
                '© ${DateTime.now().year} ElitesCircle. All rights reserved. Empowering Kingdom disciples worldwide.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(color: AppTheme.textSubtle, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Helper Widgets ──────────────────────────────────────────────────────────

class _GoldButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool large;
  const _GoldButton({required this.label, required this.icon, required this.onTap, this.large = false});

  @override
  State<_GoldButton> createState() => _GoldButtonState();
}

class _GoldButtonState extends State<_GoldButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: widget.large ? 32 : 24,
            vertical: widget.large ? 18 : 14,
          ),
          decoration: BoxDecoration(
            gradient: AppTheme.goldGradient,
            borderRadius: BorderRadius.circular(14),
            boxShadow: _hovered ? AppTheme.goldGlow : AppTheme.softGlow,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, color: Colors.black, size: 20),
              const SizedBox(width: 10),
              Text(
                widget.label,
                style: GoogleFonts.outfit(
                  fontSize: widget.large ? 16 : 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OutlineButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool large;
  const _OutlineButton({required this.label, required this.icon, required this.onTap, this.large = false});

  @override
  State<_OutlineButton> createState() => _OutlineButtonState();
}

class _OutlineButtonState extends State<_OutlineButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: widget.large ? 32 : 24,
            vertical: widget.large ? 18 : 14,
          ),
          decoration: BoxDecoration(
            color: _hovered ? AppTheme.primaryGold.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.primaryGold.withOpacity(_hovered ? 1 : 0.6), width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, color: AppTheme.primaryGold, size: 20),
              const SizedBox(width: 10),
              Text(
                widget.label,
                style: GoogleFonts.outfit(
                  fontSize: widget.large ? 16 : 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryGold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primaryGold.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primaryGold.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: GoogleFonts.outfit(
          color: AppTheme.primaryGold,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value, label;
  final IconData icon;
  const _StatItem({required this.value, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppTheme.primaryGold, size: 20),
            const SizedBox(width: 8),
            Text(
              value,
              style: GoogleFonts.outfit(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: AppTheme.textLight,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(label, style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 13)),
      ],
    );
  }
}

class _Feature {
  final IconData icon;
  final LinearGradient gradient;
  final String title, description;
  const _Feature({required this.icon, required this.gradient, required this.title, required this.description});
}

class _FeatureCard extends StatefulWidget {
  final _Feature feature;
  const _FeatureCard({super.key, required this.feature});

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _hovered ? AppTheme.elevatedNavy : AppTheme.cardNavy,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _hovered ? AppTheme.glassBorderBright : AppTheme.glassBorder,
            width: 1.2,
          ),
          boxShadow: _hovered ? AppTheme.cardShadow : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: widget.feature.gradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(widget.feature.icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 16),
            Text(widget.feature.title, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
            const SizedBox(height: 8),
            Text(widget.feature.description, style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 14, height: 1.6)),
          ],
        ),
      ),
    );
  }
}

class _HowItWorksStep extends StatelessWidget {
  final int step;
  final String title, description;
  final IconData icon;
  final bool isLast;
  final bool horizontal;

  const _HowItWorksStep({
    required this.step,
    required this.title,
    required this.description,
    required this.icon,
    this.isLast = false,
    this.horizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: horizontal ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: horizontal ? MainAxisAlignment.start : MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: AppTheme.goldGradient,
                shape: BoxShape.circle,
                boxShadow: AppTheme.goldGlow,
              ),
              child: Center(
                child: Text(
                  '$step',
                  style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.black),
                ),
              ),
            ),
            if (!isLast && !horizontal) ...[
              const SizedBox(width: 8),
              Expanded(child: Container(height: 1, color: AppTheme.glassBorder)),
            ],
          ],
        ),
        const SizedBox(height: 16),
        Icon(icon, color: AppTheme.primaryGold, size: 28),
        const SizedBox(height: 10),
        Text(title, textAlign: horizontal ? TextAlign.start : TextAlign.center, style: GoogleFonts.outfit(fontSize: 17, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
        const SizedBox(height: 8),
        Text(description, textAlign: horizontal ? TextAlign.start : TextAlign.center, style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 13, height: 1.6)),
      ],
    );

    return horizontal
        ? Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.cardNavy,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.glassBorder),
            ),
            child: content,
          )
        : Padding(padding: const EdgeInsets.all(12), child: content);
  }
}

class _Testimonial {
  final String name, role, text, initials;
  const _Testimonial({required this.name, required this.role, required this.text, required this.initials});
}

class _TestimonialCard extends StatelessWidget {
  final _Testimonial testimonial;
  const _TestimonialCard({super.key, required this.testimonial});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.cardNavy,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            ...List.generate(5, (_) => const Icon(Icons.star, color: AppTheme.primaryGold, size: 16)),
          ]),
          const SizedBox(height: 14),
          Text(
            '"${testimonial.text}"',
            style: GoogleFonts.inter(color: AppTheme.textLight, fontSize: 14, height: 1.6, fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(gradient: AppTheme.goldGradient, shape: BoxShape.circle),
                child: Center(
                  child: Text(testimonial.initials, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black)),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(testimonial.name, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
                  Text(testimonial.role, style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Widget _FooterLink(String label, VoidCallback onTap) {
  return GestureDetector(
    onTap: onTap,
    child: Text(label, style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 14)),
  );
}
