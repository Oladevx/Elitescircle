import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/features/landing/widgets/landing_kit.dart';

/// Which calling the visitor has chosen on the first screen. The choice
/// recolours the hero (purple for disciples, gold for mentors), swaps its
/// photograph and copy, and carries down into the "two callings" section.
enum Calling { disciple, mentor }

const _imgGroup = 'assets/images/landing/hero_group.jpg';
const _imgMentor = 'assets/images/landing/mentor_live.jpg';
const _imgStudy = 'assets/images/landing/cohort_study.jpg';
const _imgPrayer = 'assets/images/landing/prayer_journal.jpg';

/// Public landing page for ElitesCircle — Christian discipleship & mentorship.
class LandingHomeScreen extends StatefulWidget {
  const LandingHomeScreen({super.key});

  @override
  State<LandingHomeScreen> createState() => _LandingHomeScreenState();
}

class _LandingHomeScreenState extends State<LandingHomeScreen> {
  final _scroll = ScrollController();
  final _howKey = GlobalKey();
  final _callingsKey = GlobalKey();
  final _pricingKey = GlobalKey();
  final _faqKey = GlobalKey();
  Calling _calling = Calling.disciple;
  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final s = _scroll.offset > 8;
      if (s != _scrolled) setState(() => _scrolled = s);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _to(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(ctx,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic);
  }

  void _setCalling(Calling c) => setState(() => _calling = c);

  void _join(Calling c, {String? email}) {
    final params = <String, String>{
      'role': c == Calling.mentor ? 'mentor' : 'student',
      if (email != null && email.isNotEmpty) 'email': email,
    };
    context.go(Uri(path: RouteNames.signup, queryParameters: params).toString());
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 1000;
    final gap = wide ? 160.0 : 96.0;

    return Theme(
      data: Theme.of(context).copyWith(
        brightness: Brightness.light,
        scaffoldBackgroundColor: LandingColors.ground,
      ),
      child: Scaffold(
        backgroundColor: LandingColors.ground,
        appBar: _TopNav(
          scrolled: _scrolled,
          onHow: () => _to(_howKey),
          onMentors: () {
            _setCalling(Calling.mentor);
            _to(_callingsKey);
          },
          onPricing: () => _to(_pricingKey),
          onFaq: () => _to(_faqKey),
        ),
        body: SingleChildScrollView(
          controller: _scroll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Hero(
                calling: _calling,
                onCalling: _setCalling,
                onJoin: () => _join(_calling),
                onSecondary: () => _calling == Calling.disciple
                    ? context.push('/landing/mentors')
                    : _to(_pricingKey),
              ),
              SizedBox(height: gap * 0.75),
              KeyedSubtree(key: _howKey, child: const _HowItWorks()),
              SizedBox(height: gap),
              KeyedSubtree(
                key: _callingsKey,
                child: _TwoCallings(
                  calling: _calling,
                  onCalling: _setCalling,
                  onJoin: _join,
                  onMentors: () => context.push('/landing/mentors'),
                  onPlans: () => _to(_pricingKey),
                ),
              ),
              SizedBox(height: gap),
              const _Inside(),
              SizedBox(height: gap),
              KeyedSubtree(
                  key: _pricingKey,
                  child: _Pricing(onChoose: () => _join(Calling.mentor))),
              SizedBox(height: gap),
              KeyedSubtree(key: _faqKey, child: const _Faq()),
              SizedBox(height: gap),
              _ClosingCta(onSubmit: (e) => _join(Calling.disciple, email: e)),
              SizedBox(height: gap * 0.75),
              _Footer(
                onHow: () => _to(_howKey),
                onPricing: () => _to(_pricingKey),
                onFaq: () => _to(_faqKey),
                onTop: () => _scroll.animateTo(0,
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeInOutCubic),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Navigation — wordmark, four plain links, one action.
// ─────────────────────────────────────────────────────────────────────────────

class _TopNav extends StatelessWidget implements PreferredSizeWidget {
  const _TopNav({
    required this.scrolled,
    required this.onHow,
    required this.onMentors,
    required this.onPricing,
    required this.onFaq,
  });
  final bool scrolled;
  final VoidCallback onHow, onMentors, onPricing, onFaq;

  @override
  Size get preferredSize => const Size.fromHeight(72);

  void _menu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LandingColors.ground,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (sheet) {
        Widget item(String label, VoidCallback onTap) => InkWell(
              onTap: () {
                Navigator.pop(sheet);
                onTap();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(label, style: LandingType.statement(22)),
              ),
            );
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  const LandingWordmark(size: 18),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Close menu',
                    icon: const Icon(Icons.close_rounded,
                        color: LandingColors.ink),
                    onPressed: () => Navigator.pop(sheet),
                  ),
                ]),
                const SizedBox(height: 12),
                item('How it works', onHow),
                item('For mentors', onMentors),
                item('Pricing', onPricing),
                item('Questions', onFaq),
                const SizedBox(height: 20),
                PillButton(
                  label: 'Sign in',
                  tone: PillTone.ghost,
                  large: true,
                  expand: true,
                  onPressed: () {
                    Navigator.pop(sheet);
                    context.go(RouteNames.login);
                  },
                ),
                const SizedBox(height: 10),
                PillButton(
                  label: 'Get started free',
                  large: true,
                  expand: true,
                  onPressed: () {
                    Navigator.pop(sheet);
                    context.go(RouteNames.signup);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final compact = w < 900;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      color: scrolled ? LandingColors.tone : LandingColors.ground,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 72,
          child: LandingFrame(
            maxWidth: 1240,
            child: Row(
              children: [
                Semantics(
                  label: 'ElitesCircle home',
                  child: const LandingWordmark(size: 20),
                ),
                const Spacer(),
                if (!compact) ...[
                  LandingLink('How it works', onTap: onHow),
                  const SizedBox(width: 28),
                  LandingLink('For mentors', onTap: onMentors),
                  const SizedBox(width: 28),
                  LandingLink('Pricing', onTap: onPricing),
                  const SizedBox(width: 28),
                  LandingLink('Questions', onTap: onFaq),
                  const SizedBox(width: 40),
                  LandingLink('Sign in',
                      onTap: () => context.go(RouteNames.login)),
                  const SizedBox(width: 20),
                  PillButton(
                    label: 'Get started',
                    onPressed: () => context.go(RouteNames.signup),
                  ),
                ] else ...[
                  LandingLink('Sign in',
                      onTap: () => context.go(RouteNames.login)),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Open menu',
                    onPressed: () => _menu(context),
                    icon: const Icon(Icons.menu_rounded,
                        color: LandingColors.ink, size: 28),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero — the circle at enormous scale, cropped by the viewport.
// ─────────────────────────────────────────────────────────────────────────────

class _HeroCopy {
  const _HeroCopy(this.headline, this.line, this.cta, this.secondary, this.facts);
  final String headline, line, cta, secondary;
  final List<String> facts;

  static const disciple = _HeroCopy(
    'Find your circle.\nGrow in Christ.',
    'ElitesCircle pairs you with verified Christian mentors for live cohorts, '
        'Bible study and prayer. Free for disciples, always.',
    'Join free as a disciple',
    'Browse mentors',
    ['Free to join', 'Verified mentors', 'Web, iOS and Android'],
  );

  static const mentor = _HeroCopy(
    'Gather your circle.\nLead them well.',
    'Run your discipleship programs in one place: live classes, curriculum, '
        'prayer and enrollment. Start on the free plan.',
    'Apply to mentor',
    'See mentor plans',
    ['Free Seed plan', 'Live classes built in', 'Paystack and Stripe'],
  );
}

class _Hero extends StatefulWidget {
  const _Hero({
    required this.calling,
    required this.onCalling,
    required this.onJoin,
    required this.onSecondary,
  });
  final Calling calling;
  final ValueChanged<Calling> onCalling;
  final VoidCallback onJoin, onSecondary;

  @override
  State<_Hero> createState() => _HeroState();
}

class _HeroState extends State<_Hero> with SingleTickerProviderStateMixin {
  // One moving picture: a slow drift on the hero photograph.
  late final AnimationController _drift = AnimationController(
      vsync: this, duration: const Duration(seconds: 18));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _drift.stop();
    } else if (!_drift.isAnimating) {
      _drift.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final w = size.width;
    final wide = w >= 1000;
    final mentor = widget.calling == Calling.mentor;
    final copy = mentor ? _HeroCopy.mentor : _HeroCopy.disciple;
    final field = mentor ? LandingColors.gold : LandingColors.purple;
    final photo = mentor ? _imgMentor : _imgGroup;

    Widget photoCircle(double d) => AnimatedBuilder(
          animation: _drift,
          builder: (_, child) => ClipOval(
            child: SizedBox(
              width: d,
              height: d,
              child: Transform.scale(
                  scale: 1.02 + 0.06 * Curves.easeInOut.transform(_drift.value),
                  child: child),
            ),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 1100),
            switchInCurve: Curves.easeInOut,
            switchOutCurve: Curves.easeInOut,
            child: Image.asset(
              photo,
              key: ValueKey(photo),
              width: d,
              height: d,
              fit: BoxFit.cover,
              semanticLabel: mentor
                  ? 'A pastor teaching a live class from his desk'
                  : 'A small group studying the Bible together in a circle',
            ),
          ),
        );

    final text = _HeroText(
      copy: copy,
      calling: widget.calling,
      onCalling: widget.onCalling,
      onJoin: widget.onJoin,
      onSecondary: widget.onSecondary,
      wide: wide,
    );

    if (wide) {
      final h = math.max(640.0, math.min(size.height - 72, 860.0));
      final d = h * 1.32;
      final p = math.min(h * 0.64, w * 0.33);
      return SizedBox(
        height: h,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            // The motif, enormous and flat.
            AnimatedPositioned(
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeInOutCubic,
              left: w * (mentor ? 0.55 : 0.57),
              top: (h - d) / 2 + h * 0.06,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeInOut,
                width: d,
                height: d,
                decoration: BoxDecoration(color: field, shape: BoxShape.circle),
              ),
            ),
            Positioned(
              left: w * 0.705 - p / 2,
              top: h * 0.5 - p / 2,
              child: photoCircle(p),
            ),
            Positioned.fill(
              child: LandingFrame(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(widthFactor: 0.48, child: text),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Phone and tablet: the circle comes first, cropped by the top-right edge.
    final p = math.min(w * 0.72, 420.0);
    final d = w * 1.25;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: p + 40,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                left: w * 0.18,
                top: -d * 0.42,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 900),
                  width: d,
                  height: d,
                  decoration:
                      BoxDecoration(color: field, shape: BoxShape.circle),
                ),
              ),
              Positioned(
                left: (w - p) / 2,
                top: 16,
                child: photoCircle(p),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        LandingFrame(child: text),
      ],
    );
  }
}

class _HeroText extends StatelessWidget {
  const _HeroText({
    required this.copy,
    required this.calling,
    required this.onCalling,
    required this.onJoin,
    required this.onSecondary,
    required this.wide,
  });
  final _HeroCopy copy;
  final Calling calling;
  final ValueChanged<Calling> onCalling;
  final VoidCallback onJoin, onSecondary;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final mentor = calling == Calling.mentor;
    return LayoutBuilder(builder: (context, c) {
      final size = math.min(wide ? 84.0 : 56.0, c.maxWidth / 9.2);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CallingSwitch(value: calling, onChanged: onCalling),
          SizedBox(height: wide ? 36 : 28),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            layoutBuilder: (cur, prev) => Stack(
                alignment: Alignment.topLeft, children: [...prev, if (cur != null) cur]),
            child: Semantics(
              key: ValueKey(copy.headline),
              header: true,
              child: Text(copy.headline, style: LandingType.display(size)),
            ),
          ),
          SizedBox(height: wide ? 28 : 20),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              layoutBuilder: (cur, prev) => Stack(
                  alignment: Alignment.topLeft,
                  children: [...prev, if (cur != null) cur]),
              child: Text(copy.line,
                  key: ValueKey(copy.line),
                  style: LandingType.body(size: wide ? 19 : 17)),
            ),
          ),
          SizedBox(height: wide ? 36 : 28),
          Wrap(
            spacing: 20,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              PillButton(
                label: copy.cta,
                tone: mentor ? PillTone.gold : PillTone.purple,
                large: true,
                icon: Icons.arrow_forward_rounded,
                onPressed: onJoin,
              ),
              LandingLink(copy.secondary, onTap: onSecondary, size: 16),
            ],
          ),
          SizedBox(height: wide ? 40 : 28),
          Wrap(
            spacing: 24,
            runSpacing: 8,
            children: [
              for (final f in copy.facts)
                Row(mainAxisSize: MainAxisSize.min, children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 600),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                        color:
                            mentor ? LandingColors.gold : LandingColors.purple,
                        shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Text(f,
                      style: LandingType.small(
                          color: LandingColors.ink, weight: FontWeight.w600)),
                ]),
            ],
          ),
        ],
      );
    });
  }
}

/// The live thing: choose your calling. A round knob slides between them.
class _CallingSwitch extends StatelessWidget {
  const _CallingSwitch({required this.value, required this.onChanged});
  final Calling value;
  final ValueChanged<Calling> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget seg(Calling c, String label) {
      final on = value == c;
      final color = c == Calling.mentor ? LandingColors.gold : LandingColors.purple;
      return Semantics(
        button: true,
        selected: on,
        label: label,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onChanged(c);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              height: 44,
              padding: const EdgeInsets.only(left: 6, right: 18),
              decoration: ShapeDecoration(
                color: on ? Colors.white : Colors.transparent,
                shape: const StadiumBorder(),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: on ? color : LandingColors.tone2,
                    shape: BoxShape.circle,
                  ),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: on ? 1 : 0,
                    child: const Icon(Icons.check_rounded,
                        size: 18, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 10),
                Text(label,
                    style: GoogleFonts.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: on ? LandingColors.ink : LandingColors.muted)),
              ]),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const ShapeDecoration(
          color: LandingColors.tone, shape: StadiumBorder()),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        seg(Calling.disciple, 'I want to grow'),
        seg(Calling.mentor, 'I want to lead'),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// How it works — many scattered people gather into one circle, then grow.
// ─────────────────────────────────────────────────────────────────────────────

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  static const _steps = [
    (
      'Find',
      'Browse verified mentors in ministry, leadership and Christian living, '
          'and choose one whose teaching you trust.'
    ),
    (
      'Gather',
      'Join a cohort that meets live each week, with lessons, assignments '
          'and a prayer wall of its own.'
    ),
    (
      'Grow',
      'Track your progress lesson by lesson, earn certificates, and keep '
          'walking with the people who know your name.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 900;
    final headingSize = wide ? math.min(60.0, w * 0.04) : 36.0;

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text('How a circle forms', style: LandingType.heading(headingSize)),
        ),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            'Discipleship has always happened in small groups around a teacher. '
            'ElitesCircle gives that group a home: one place to find each other, '
            'meet, study and pray.',
            style: LandingType.body(),
          ),
        ),
      ],
    );

    Widget stepText((String, String) s) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.$1, style: LandingType.statement(22)),
            const SizedBox(height: 8),
            Text(s.$2, style: LandingType.body(size: 16)),
          ],
        );

    if (wide) {
      return LandingFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Reveal(child: heading),
            const SizedBox(height: 56),
            const Reveal(
              delay: Duration(milliseconds: 80),
              child: AspectRatio(aspectRatio: 4.2, child: _GatherDiagram()),
            ),
            const SizedBox(height: 40),
            Reveal(
              delay: const Duration(milliseconds: 160),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    if (i > 0) const SizedBox(width: 48),
                    Expanded(child: stepText(_steps[i])),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    return LandingFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Reveal(child: heading),
          const SizedBox(height: 36),
          Reveal(
            delay: const Duration(milliseconds: 80),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(
                    width: 120,
                    child: _GatherDiagram(vertical: true),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < 3; i++) ...[
                          if (i > 0) const SizedBox(height: 36),
                          stepText(_steps[i]),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GatherDiagram extends StatefulWidget {
  const _GatherDiagram({this.vertical = false});
  final bool vertical;

  @override
  State<_GatherDiagram> createState() => _GatherDiagramState();
}

class _GatherDiagramState extends State<_GatherDiagram>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1800));
  ScrollPosition? _pos;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _c.value = 1;
      _started = true;
      return;
    }
    _pos?.removeListener(_check);
    _pos = Scrollable.maybeOf(context)?.position;
    _pos?.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (_started || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top < MediaQuery.sizeOf(context).height * 0.8) {
      _started = true;
      _pos?.removeListener(_check);
      _c.forward();
    }
  }

  @override
  void dispose() {
    _pos?.removeListener(_check);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Diagram: scattered dots gather into a circle, then settle into '
          'ordered rows — finding a mentor, gathering in a cohort, growing.',
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(
          painter: _GatherPainter(
            Curves.easeInOutCubic.transform(_c.value),
            vertical: widget.vertical,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _GatherPainter extends CustomPainter {
  _GatherPainter(this.t, {required this.vertical});
  final double t;
  final bool vertical;

  static const _n = 36; // dots per zone

  @override
  void paint(Canvas canvas, Size size) {
    // Work in a "long axis × short axis" space and map at the end.
    final long = vertical ? size.height : size.width;
    final short = vertical ? size.width : size.height;
    final zone = long / 3;
    final r = math.max(3.5, math.min(short / 34, 7.5));
    final rnd = math.Random(7);
    Offset map(double a, double b) => vertical ? Offset(b, a) : Offset(a, b);

    final paintPale = Paint()..color = LandingColors.purpleSoft;
    final paintTone = Paint()..color = LandingColors.tone2;
    final paintAccent = Paint()..color = LandingColors.purple;
    final paintGold = Paint()..color = LandingColors.gold;

    Offset scatter(int zoneIndex) => Offset(
          zone * zoneIndex + r + rnd.nextDouble() * (zone - 2 * r),
          r + rnd.nextDouble() * (short - 2 * r),
        );

    // Zone 1: scattered, two pale tones. Always scattered.
    for (var i = 0; i < _n; i++) {
      final p = scatter(0);
      canvas.drawCircle(map(p.dx, p.dy), r, i.isEven ? paintPale : paintTone);
    }

    // Zone 2: scattered → gathered into one ring around a gold centre.
    final cx = zone * 1.5;
    final cy = short / 2;
    final ringR = math.min(zone, short) * 0.36;
    for (var i = 0; i < _n; i++) {
      final from = scatter(1);
      final ang = (i / _n) * math.pi * 2 - math.pi / 2;
      final to = Offset(cx + math.cos(ang) * ringR, cy + math.sin(ang) * ringR);
      final p = Offset.lerp(from, to, t)!;
      final paint = Paint()
        ..color = Color.lerp(LandingColors.purpleSoft, LandingColors.purple, t)!;
      canvas.drawCircle(map(p.dx, p.dy), r, paint);
    }
    canvas.drawCircle(map(cx, cy), r * 2.4 * t, paintGold);

    // Zone 3: scattered → neat rows in the accent.
    const cols = 9;
    const rows = 4;
    final gx = (zone - 4 * r) / (cols - 1);
    final gy = math.min((short - 4 * r) / (rows - 1), gx * 1.6);
    final oy = (short - gy * (rows - 1)) / 2;
    for (var i = 0; i < _n; i++) {
      final from = scatter(2);
      final to = Offset(zone * 2 + 2 * r + (i % cols) * gx, oy + (i ~/ cols) * gy);
      final p = Offset.lerp(from, to, t)!;
      canvas.drawCircle(map(p.dx, p.dy), r,
          t > 0.98 ? paintAccent : (Paint()..color = Color.lerp(LandingColors.tone2, LandingColors.purple, t)!));
    }
  }

  @override
  bool shouldRepaint(_GatherPainter old) => old.t != t || old.vertical != vertical;
}

// ─────────────────────────────────────────────────────────────────────────────
// Two callings — a square-ish split: a round photo and the plan for each path.
// ─────────────────────────────────────────────────────────────────────────────

class _TwoCallings extends StatelessWidget {
  const _TwoCallings({
    required this.calling,
    required this.onCalling,
    required this.onJoin,
    required this.onMentors,
    required this.onPlans,
  });
  final Calling calling;
  final ValueChanged<Calling> onCalling;
  final void Function(Calling) onJoin;
  final VoidCallback onMentors, onPlans;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 900;
    final mentor = calling == Calling.mentor;

    final title = mentor ? 'Run your school of discipleship' : 'Free to join, built to grow';
    final desc = mentor
        ? 'Set up a program in minutes, teach live, review work and get paid, '
            'without stitching five tools together.'
        : 'Find a mentor you trust, learn in a cohort that meets live, and keep '
            'praying with people who know your name.';
    final bullets = mentor
        ? const [
            'Build programs with modules, lessons, quizzes and assignments',
            'Host live classes and audio rooms, with recordings saved',
            'Offer free or paid enrollment through Paystack or Stripe',
            'Take 1-on-1 bookings from your own availability',
          ]
        : const [
            'Browse verified leaders in ministry, leadership and Christian living',
            'Join cohorts with live classes, lessons and assignments',
            'Share prayer requests and receive personal guidance',
            'Earn certificates anyone can verify as you finish programs',
          ];
    final accent = mentor ? LandingColors.gold : LandingColors.purple;
    final photo = mentor ? _imgGroup : _imgStudy;
    final align = mentor ? const Alignment(-0.3, 0) : const Alignment(0.1, 0);

    Widget tabs() => Wrap(spacing: 28, children: [
          for (final c in Calling.values)
            Semantics(
              button: true,
              selected: c == calling,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => onCalling(c),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        c == Calling.disciple ? 'For disciples' : 'For mentors',
                        style: GoogleFonts.manrope(
                          fontSize: 18,
                          fontWeight:
                              c == calling ? FontWeight.w800 : FontWeight.w600,
                          color: c == calling
                              ? LandingColors.ink
                              : LandingColors.muted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: c == calling ? 10 : 0,
                        height: 10,
                        decoration: BoxDecoration(
                            color: c == Calling.mentor
                                ? LandingColors.gold
                                : LandingColors.purple,
                            shape: BoxShape.circle),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ]);

    Widget actions() {
      final primary = PillButton(
        label: mentor ? 'Apply to mentor' : 'Join as a disciple',
        tone: mentor ? PillTone.gold : PillTone.purple,
        large: true,
        expand: !wide,
        icon: Icons.arrow_forward_rounded,
        onPressed: () => onJoin(calling),
      );
      final secondary = PillButton(
        label: mentor ? 'See mentor plans' : 'Browse mentors',
        tone: PillTone.light,
        large: true,
        expand: !wide,
        onPressed: mentor ? onPlans : onMentors,
      );
      return wide
          ? Wrap(spacing: 12, runSpacing: 12, children: [primary, secondary])
          : Column(children: [primary, const SizedBox(height: 10), secondary]);
    }

    final copy = AnimatedSwitcher(
      duration: const Duration(milliseconds: 380),
      layoutBuilder: (cur, prev) =>
          Stack(alignment: Alignment.topLeft, children: [...prev, if (cur != null) cur]),
      child: Column(
        key: ValueKey(calling),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: LandingType.heading(wide ? 44 : 32)),
          ),
          const SizedBox(height: 20),
          Text(desc, style: LandingType.body(size: 18)),
          const SizedBox(height: 24),
          for (final b in bullets) CircleBullet(b, color: accent),
        ],
      ),
    );

    final photoSize = wide ? math.min(w * 0.36, 500.0) : w - 2 * LandingFrame.margin(w);

    final photoWidget = AnimatedSwitcher(
      duration: const Duration(milliseconds: 600),
      child: CirclePhoto(
        photo,
        key: ValueKey(photo),
        size: photoSize,
        alignment: align,
        semantic: mentor
            ? 'A mentor leading a small group Bible study'
            : 'Students studying scripture together outdoors',
      ),
    );

    return Container(
      color: LandingColors.tone,
      padding: EdgeInsets.symmetric(vertical: wide ? 112 : 64),
      child: LandingFrame(
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: Center(child: Reveal(child: photoWidget))),
                  const SizedBox(width: 64),
                  Expanded(
                    child: Reveal(
                      delay: const Duration(milliseconds: 90),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          tabs(),
                          const SizedBox(height: 40),
                          copy,
                          const SizedBox(height: 36),
                          actions(),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  tabs(),
                  const SizedBox(height: 28),
                  Reveal(child: photoWidget),
                  const SizedBox(height: 32),
                  copy,
                  const SizedBox(height: 28),
                  actions(),
                ],
              ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// What's inside — statements with switches. Each band can be turned on to
// show what the feature does; two are on at load.
// ─────────────────────────────────────────────────────────────────────────────

class _Inside extends StatefulWidget {
  const _Inside();

  @override
  State<_Inside> createState() => _InsideState();
}

class _InsideState extends State<_Inside> {
  final _on = <int>{0, 1};

  static const _rows = [
    (
      'Live classes that feel like the room',
      'HD video classes and audio stages, with recordings kept for anyone who missed it.',
      LandingColors.purpleSoft,
    ),
    (
      'A prayer wall your circle carries',
      'Post requests openly or anonymously; your mentor and cohort pray and respond.',
      LandingColors.goldSoft,
    ),
    (
      'Lessons, quizzes and assignments together',
      'Mentors build the curriculum once; disciples track progress lesson by lesson.',
      LandingColors.tone2,
    ),
    (
      'Certificates anyone can verify',
      'Every finished program issues a certificate with its own public verification page.',
      LandingColors.purpleSoft,
    ),
    (
      'Payments that work where you live',
      'Paystack for card, bank transfer, USSD and mobile money, or Stripe elsewhere.',
      LandingColors.goldSoft,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 900;
    final m = LandingFrame.margin(w);
    final inner = math.min(1240.0, w - 2 * m);
    final side = (w - inner) / 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LandingFrame(
          child: Reveal(
            child: SizedBox(
             width: double.infinity,
             child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              runSpacing: 24,
              spacing: 48,
              children: [
                Semantics(
                  header: true,
                  child: Text('Everything a ministry needs',
                      style: LandingType.heading(
                          wide ? math.min(60.0, w * 0.04) : 34)),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Text(
                    'Turn each one on to see what it does.',
                    style: LandingType.body(),
                  ),
                ),
              ],
             ),
            ),
          ),
        ),
        SizedBox(height: wide ? 48 : 32),
        for (var i = 0; i < _rows.length; i++)
          Reveal(
            delay: Duration(milliseconds: 60 * i),
            child: _SwitchBand(
              text: _rows[i].$1,
              detail: _rows[i].$2,
              fill: _rows[i].$3,
              on: _on.contains(i),
              photo: i == 1 ? _imgPrayer : null,
              side: side,
              wide: wide,
              onChanged: (v) => setState(() => v ? _on.add(i) : _on.remove(i)),
            ),
          ),
      ],
    );
  }
}

class _SwitchBand extends StatelessWidget {
  const _SwitchBand({
    required this.text,
    required this.detail,
    required this.fill,
    required this.on,
    required this.side,
    required this.wide,
    required this.onChanged,
    this.photo,
  });
  final String text, detail;
  final String? photo;
  final Color fill;
  final bool on, wide;
  final double side;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: on,
      label: text,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(!on),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            color: on ? fill : LandingColors.ground,
            padding: EdgeInsets.symmetric(
                horizontal: side, vertical: wide ? 34 : 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 260),
                        style: LandingType.statement(wide ? 34 : 22,
                            color: on ? LandingColors.ink : LandingColors.muted),
                        child: Text(text),
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.topLeft,
                        child: on
                            ? Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Text(detail,
                                    style: LandingType.body(size: wide ? 17 : 16)),
                              )
                            : const SizedBox(width: double.infinity),
                      ),
                    ],
                  ),
                ),
                if (photo != null && wide)
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    child: on
                        ? Padding(
                            padding: const EdgeInsets.only(left: 24),
                            child: CirclePhoto(photo!,
                                size: 112,
                                semantic: 'Hands resting on an open Bible beside a prayer journal'),
                          )
                        : const SizedBox.shrink(),
                  ),
                const SizedBox(width: 24),
                _RoundToggle(on: on, onChanged: onChanged),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundToggle extends StatelessWidget {
  const _RoundToggle({required this.on, required this.onChanged});
  final bool on;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      actions: {
        ActivateIntent:
            CallbackAction<ActivateIntent>(onInvoke: (_) => onChanged(!on)),
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        width: 64,
        height: 36,
        padding: const EdgeInsets.all(4),
        decoration: ShapeDecoration(
          color: on ? LandingColors.ink : LandingColors.tone2,
          shape: const StadiumBorder(),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          alignment: on ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 28,
            height: 28,
            decoration:
                const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Pricing — plans that step up like a bar chart.
// ─────────────────────────────────────────────────────────────────────────────

class _Plan {
  const _Plan(this.name, this.price, this.per, this.blurb, this.lines, this.cta,
      this.fill, this.strip, this.fg, this.height);
  final String name, price, per, blurb, cta;
  final List<String> lines;
  final Color fill, strip, fg;
  final double height;
}

class _Pricing extends StatelessWidget {
  const _Pricing({required this.onChoose});
  final VoidCallback onChoose;

  static const _plans = [
    _Plan(
      'Seed Mentor',
      'Free',
      '',
      'Start discipling at no cost.',
      [
        'Verified mentor profile',
        '1 active cohort, up to 15 disciples',
        'Live classes',
        'Prayer wall and community',
      ],
      'Start free',
      LandingColors.tone2,
      Color(0xFFD9CFEE),
      LandingColors.ink,
      430,
    ),
    _Plan(
      'Kingdom Builder',
      '\$9',
      '/month',
      'For pastors and teachers running several cohorts.',
      [
        'Everything in Seed',
        'Up to 5 active cohorts',
        'Unlimited disciples',
        'Session recording archive',
        'Priority verification review',
      ],
      'Choose Kingdom Builder',
      LandingColors.purple,
      LandingColors.purpleHover,
      Colors.white,
      510,
    ),
    _Plan(
      'Ministry Leader',
      '\$19',
      '/month',
      'For churches and networks with many tracks and leaders.',
      [
        'Everything in Kingdom Builder',
        'Unlimited active cohorts',
        'Multi-leader team access',
        'Custom certificates',
        'Dedicated priority support',
      ],
      'Choose Ministry Leader',
      LandingColors.purpleDeep,
      Color(0xFF170A2E),
      Colors.white,
      590,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 1000;

    final heading = Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 48,
      runSpacing: 20,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Semantics(
            header: true,
            child: Text('Free for disciples.\nSimple plans for mentors.',
                style: LandingType.heading(wide ? math.min(56.0, w * 0.038) : 32)),
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Text(
            'Mentors set their own prices for programs and sessions. '
            'ElitesCircle keeps 10% of paid enrollments, and nothing on free ones.',
            style: LandingType.body(),
          ),
        ),
      ],
    );

    final tiles = [
      for (var i = 0; i < _plans.length; i++)
        _PlanTile(plan: _plans[i], wide: wide, onTap: onChoose),
    ];

    return LandingFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Reveal(child: SizedBox(width: double.infinity, child: heading)),
          SizedBox(height: wide ? 56 : 32),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < tiles.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Reveal(
                        delay: Duration(milliseconds: 90 * i), child: tiles[i]),
                  ),
                ],
              ],
            )
          else
            for (var i = 0; i < tiles.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              Reveal(child: tiles[i]),
            ],
          const SizedBox(height: 20),
          Text('Payments are processed by Paystack or Stripe, depending on your country.',
              style: LandingType.small()),
        ],
      ),
    );
  }
}

class _PlanTile extends StatefulWidget {
  const _PlanTile({required this.plan, required this.wide, required this.onTap});
  final _Plan plan;
  final bool wide;
  final VoidCallback onTap;

  @override
  State<_PlanTile> createState() => _PlanTileState();
}

class _PlanTileState extends State<_PlanTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.plan;
    final fgMuted = p.fg == Colors.white ? LandingColors.onDarkMuted : LandingColors.muted;
    final body = Padding(
      padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(p.name, style: LandingType.statement(24, color: p.fg)),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(p.price,
                  style: LandingType.display(widget.wide ? 56 : 44, color: p.fg)),
              if (p.per.isNotEmpty) ...[
                const SizedBox(width: 6),
                Text(p.per, style: LandingType.body(color: fgMuted)),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(p.blurb, style: LandingType.body(color: p.fg, size: 16)),
          const SizedBox(height: 16),
          for (final l in p.lines)
            CircleBullet(l,
                color: p.fg == Colors.white ? LandingColors.goldSoft : LandingColors.purple,
                textColor: p.fg),
        ],
      ),
    );

    final strip = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Semantics(
        button: true,
        label: p.cta,
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 28),
            color: _hover ? Color.lerp(p.strip, Colors.black, 0.12) : p.strip,
            child: Row(children: [
              Expanded(
                child: Text(p.cta,
                    style: GoogleFonts.manrope(
                        fontSize: 16, fontWeight: FontWeight.w700, color: p.fg)),
              ),
              AnimatedSlide(
                duration: const Duration(milliseconds: 180),
                offset: Offset(_hover ? 0.25 : 0, 0),
                child: Icon(Icons.arrow_forward_rounded, color: p.fg, size: 20),
              ),
            ]),
          ),
        ),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        color: p.fill,
        height: widget.wide ? p.height : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.wide) Expanded(child: body) else body,
            strip,
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FAQ — tabbed index cards, one open at a time.
// ─────────────────────────────────────────────────────────────────────────────

class _Faq extends StatefulWidget {
  const _Faq();

  @override
  State<_Faq> createState() => _FaqState();
}

class _FaqState extends State<_Faq> {
  int _open = 0;

  static const _items = [
    (
      'Verification',
      'How are mentors verified?',
      'Every mentor goes through a multi-stage review of their credentials, '
          'ministry experience and character references before they can teach '
          'or mentor on ElitesCircle.'
    ),
    (
      'Cost',
      'What does it cost to join as a disciple?',
      'Joining is free. You only pay if you enroll in a paid program, cohort '
          'or 1-on-1 session that a mentor has chosen to charge for.'
    ),
    (
      'Earnings',
      'How do mentors earn?',
      'Mentors set their own prices for programs and sessions. ElitesCircle '
          'takes a transparent 10% fee on paid enrollments and gives you the '
          'tools to manage the rest.'
    ),
    (
      'Devices',
      'Can I join live sessions on my phone?',
      'Yes. ElitesCircle works on the web, iOS and Android, with live classes '
          'and audio rooms built in.'
    ),
    (
      'Payments',
      'How does payment work?',
      'Payments are processed securely by Paystack (card, bank transfer, USSD, '
          'mobile money) or Stripe, depending on your country.'
    ),
  ];

  static const _fills = [
    LandingColors.tone,
    LandingColors.purpleSoft,
    LandingColors.goldSoft,
  ];

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 900;
    final step = wide ? 150.0 : 40.0;
    final tabW = wide ? 200.0 : 132.0;

    return LandingFrame(
      maxWidth: 920,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Reveal(
            child: Semantics(
              header: true,
              child: Text('Questions, answered',
                  style: LandingType.heading(wide ? math.min(56.0, w * 0.04) : 34)),
            ),
          ),
          SizedBox(height: wide ? 48 : 32),
          for (var i = 0; i < _items.length; i++)
            Reveal(
              delay: Duration(milliseconds: 50 * i),
              child: _IndexCard(
                topic: _items[i].$1,
                question: _items[i].$2,
                answer: _items[i].$3,
                fill: _fills[i % _fills.length],
                open: _open == i,
                tabOffset: math.min(step * i, math.max(0.0, w - 2 * LandingFrame.margin(w) - tabW)),
                tabWidth: tabW,
                wide: wide,
                onTap: () => setState(() => _open = _open == i ? -1 : i),
              ),
            ),
        ],
      ),
    );
  }
}

class _IndexCard extends StatelessWidget {
  const _IndexCard({
    required this.topic,
    required this.question,
    required this.answer,
    required this.fill,
    required this.open,
    required this.tabOffset,
    required this.tabWidth,
    required this.wide,
    required this.onTap,
  });
  final String topic, question, answer;
  final Color fill;
  final bool open, wide;
  final double tabOffset, tabWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      expanded: open,
      label: question,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The tab: one filled shape with the card below it.
                Padding(
                  padding: EdgeInsets.only(left: tabOffset),
                  child: Container(
                    width: tabWidth,
                    height: 40,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    decoration: BoxDecoration(
                      color: fill,
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    child: Text(topic,
                        style: LandingType.small(
                            color: LandingColors.ink, weight: FontWeight.w700)),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(
                      wide ? 28 : 20, 22, wide ? 28 : 20, open ? 28 : 22),
                  decoration: BoxDecoration(
                    color: fill,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(tabOffset == 0 ? 0 : 20),
                      topRight: const Radius.circular(20),
                      bottomLeft: const Radius.circular(20),
                      bottomRight: const Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(
                          child: Text(question,
                              style: LandingType.statement(wide ? 22 : 19,
                                  weight: FontWeight.w700)),
                        ),
                        const SizedBox(width: 16),
                        AnimatedRotation(
                          turns: open ? 0.125 : 0,
                          duration: const Duration(milliseconds: 220),
                          child: const Icon(Icons.add_rounded,
                              color: LandingColors.ink, size: 26),
                        ),
                      ]),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.topLeft,
                        child: open
                            ? Padding(
                                padding: const EdgeInsets.only(top: 14),
                                child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 620),
                                  child: Text(answer,
                                      style: LandingType.body(
                                          size: wide ? 17 : 16)),
                                ),
                              )
                            : const SizedBox(width: double.infinity),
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

// ─────────────────────────────────────────────────────────────────────────────
// Closing call to action — a sentence with a blank in it.
// ─────────────────────────────────────────────────────────────────────────────

class _ClosingCta extends StatefulWidget {
  const _ClosingCta({required this.onSubmit});
  final ValueChanged<String> onSubmit;

  @override
  State<_ClosingCta> createState() => _ClosingCtaState();
}

class _ClosingCtaState extends State<_ClosingCta> {
  final _email = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _go() {
    final e = _email.text.trim();
    if (e.isNotEmpty && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
      setState(() => _error = 'That email doesn’t look right yet.');
      return;
    }
    setState(() => _error = null);
    widget.onSubmit(e);
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 900;
    final size = wide ? math.min(64.0, w * 0.045) : 34.0;

    final field = Container(
      height: size * 1.15,
      width: wide ? size * 7.5 : double.infinity,
      padding: EdgeInsets.symmetric(horizontal: size * 0.45),
      decoration: const ShapeDecoration(
          color: LandingColors.tone, shape: StadiumBorder()),
      alignment: Alignment.centerLeft,
      child: TextField(
        controller: _email,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.go,
        onSubmitted: (_) => _go(),
        style: LandingType.statement(size * 0.5, weight: FontWeight.w600),
        cursorColor: LandingColors.purple,
        decoration: InputDecoration(
          isCollapsed: true,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          hintText: 'your email',
          hintStyle: LandingType.statement(size * 0.5,
              color: LandingColors.muted, weight: FontWeight.w500),
        ),
      ),
    );

    final button = Semantics(
      button: true,
      label: 'Join the circle',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: _go,
          child: Container(
            height: size * 1.15,
            padding: EdgeInsets.symmetric(horizontal: size * 0.5),
            width: wide ? null : double.infinity,
            decoration: const ShapeDecoration(
                color: LandingColors.purple, shape: StadiumBorder()),
            alignment: wide ? null : Alignment.center,
            child: Text('join.',
                style: LandingType.heading(size * 0.8, color: Colors.white)),
          ),
        ),
      ),
    );

    return LandingFrame(
      child: Reveal(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text('Your circle is waiting.', style: LandingType.heading(size)),
            ),
            SizedBox(height: size * 0.3),
            if (wide)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Bring', style: LandingType.heading(size)),
                  SizedBox(width: size * 0.25),
                  field,
                  SizedBox(width: size * 0.25),
                  Text('and', style: LandingType.heading(size)),
                  SizedBox(width: size * 0.25),
                  button,
                ],
              )
            else ...[
              Text('Bring your email and join.',
                  style: LandingType.body(color: LandingColors.muted)),
              const SizedBox(height: 16),
              field,
              const SizedBox(height: 10),
              button,
            ],
            const SizedBox(height: 20),
            Text(
              _error ??
                  'We’ll take you to a one-minute sign-up with your email filled in. '
                      'Free for disciples, always.',
              style: LandingType.body(
                  size: 16,
                  color: _error != null ? const Color(0xFFB42318) : LandingColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Footer — the name returns at full width, built around the circle.
// ─────────────────────────────────────────────────────────────────────────────

class _Footer extends StatelessWidget {
  const _Footer({
    required this.onHow,
    required this.onPricing,
    required this.onFaq,
    required this.onTop,
  });
  final VoidCallback onHow, onPricing, onFaq, onTop;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 900;

    Widget col(String title, List<(String, VoidCallback)> links) => SizedBox(
          width: wide ? 200 : (w - 2 * LandingFrame.margin(w) - 24) / 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: LandingType.small(
                      color: LandingColors.onDarkMuted, weight: FontWeight.w600)),
              const SizedBox(height: 10),
              for (final l in links)
                LandingLink(l.$1,
                    onTap: l.$2,
                    color: LandingColors.onDark,
                    hoverColor: LandingColors.goldSoft),
            ],
          ),
        );

    return Container(
      color: LandingColors.purpleDeep,
      padding: EdgeInsets.only(top: wide ? 96 : 64, bottom: 32),
      child: LandingFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The mark, built large: the wordmark with the circle closing it.
            LayoutBuilder(builder: (context, c) {
              final s = c.maxWidth / 6.4;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.bottomLeft,
                      child: Text('ElitesCircle',
                          style: LandingType.display(s * 1.2,
                              color: LandingColors.onDark)),
                    ),
                  ),
                  SizedBox(width: s * 0.12),
                  Container(
                    width: s * 0.62,
                    height: s * 0.62,
                    margin: EdgeInsets.only(bottom: s * 0.16),
                    decoration: const BoxDecoration(
                        color: LandingColors.gold, shape: BoxShape.circle),
                  ),
                ],
              );
            }),
            SizedBox(height: wide ? 64 : 40),
            Wrap(
              spacing: 24,
              runSpacing: 32,
              alignment: WrapAlignment.spaceBetween,
              children: [
                col('Platform', [
                  ('How it works', onHow),
                  ('Pricing', onPricing),
                  ('Browse mentors', () => context.push('/landing/mentors')),
                ]),
                col('Company', [
                  ('About our vision', () => context.push('/landing/about')),
                  ('Contact', () => context.push('/landing/contact')),
                  ('Questions', onFaq),
                ]),
                col('Account', [
                  ('Sign in', () => context.go(RouteNames.login)),
                  ('Create an account', () => context.go(RouteNames.signup)),
                  ('Apply to mentor',
                      () => context.go('${RouteNames.signup}?role=mentor')),
                ]),
                col('Legal', [
                  ('Terms of service', () => context.push(RouteNames.terms)),
                  ('Privacy policy', () => context.push(RouteNames.privacy)),
                ]),
              ],
            ),
            SizedBox(height: wide ? 72 : 48),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '© ${DateTime.now().year} ElitesCircle. Discipleship, together.',
                    style: LandingType.small(color: LandingColors.onDarkMuted),
                  ),
                ),
                PillButton(
                  label: 'Back to top',
                  tone: PillTone.light,
                  icon: Icons.arrow_upward_rounded,
                  onPressed: onTop,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
