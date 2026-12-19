import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ElitesCircle public-site kit.
//
// One motif runs the whole public site: the circle in the name. It appears
// once at enormous scale in the hero, as the mask for every photograph, as the
// shape of every button and toggle knob, and as the bullet beside list items.
// Surfaces are separated by flat tone steps — no gradients, glows or
// hairlines. Purple is the disciple's colour; gold is the mentor's.
// ─────────────────────────────────────────────────────────────────────────────

class LandingColors {
  LandingColors._();

  static const ground = Color(0xFFFCFBFE);
  static const tone = Color(0xFFF2EEF9); // one step down from the ground
  static const tone2 = Color(0xFFE8E1F5); // two steps down
  static const ink = Color(0xFF1A0D3D);
  static const muted = Color(0xFF574C70);
  static const purple = Color(0xFF6D28D9);
  static const purpleHover = Color(0xFF5B21B6);
  static const purpleDeep = Color(0xFF241046);
  static const purpleSoft = Color(0xFFDCCFF7);
  static const gold = Color(0xFFB45309);
  static const goldHover = Color(0xFF92400E);
  static const goldSoft = Color(0xFFF6E3C3);
  static const onDark = Color(0xFFF7F3FF);
  static const onDarkMuted = Color(0xFFC9BEE6);
}

/// The five type steps used on the public site. Nothing else.
class LandingType {
  LandingType._();

  /// Step 1 — the hero headline.
  static TextStyle display(double size, {Color color = LandingColors.ink}) =>
      GoogleFonts.fraunces(
        fontSize: size,
        height: 1.02,
        fontWeight: FontWeight.w600,
        letterSpacing: -size * 0.035,
        color: color,
      );

  /// Step 2 — section headings.
  static TextStyle heading(double size, {Color color = LandingColors.ink}) =>
      GoogleFonts.fraunces(
        fontSize: size,
        height: 1.08,
        fontWeight: FontWeight.w600,
        letterSpacing: -size * 0.025,
        color: color,
      );

  /// Step 3 — statements and card titles.
  static TextStyle statement(double size,
          {Color color = LandingColors.ink, FontWeight weight = FontWeight.w600}) =>
      GoogleFonts.manrope(
        fontSize: size,
        height: 1.25,
        fontWeight: weight,
        letterSpacing: -size * 0.015,
        color: color,
      );

  /// Step 4 — running text.
  static TextStyle body({Color color = LandingColors.ink, double size = 17}) =>
      GoogleFonts.manrope(
        fontSize: size,
        height: 1.55,
        fontWeight: FontWeight.w400,
        color: color,
      );

  /// Step 5 — small text, never below 14px.
  static TextStyle small(
          {Color color = LandingColors.muted,
          FontWeight weight = FontWeight.w500}) =>
      GoogleFonts.manrope(
        fontSize: 14.5,
        height: 1.45,
        fontWeight: weight,
        color: color,
      );
}

/// Page frame: one pair of equal outer margins and one max content width.
class LandingFrame extends StatelessWidget {
  const LandingFrame({required this.child, this.maxWidth = 1240, super.key});
  final Widget child;
  final double maxWidth;

  static double margin(double width) {
    if (width < 600) return 20;
    if (width < 1024) return 32;
    return 48;
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: margin(w)),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}

enum PillTone { purple, gold, ink, light, ghost }

/// The one button shape on the public site: a flat, fully round pill.
class PillButton extends StatefulWidget {
  const PillButton({
    required this.label,
    required this.onPressed,
    this.tone = PillTone.purple,
    this.large = false,
    this.icon,
    this.expand = false,
    this.loading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final PillTone tone;
  final bool large;
  final IconData? icon;
  final bool expand;
  final bool loading;

  @override
  State<PillButton> createState() => _PillButtonState();
}

class _PillButtonState extends State<PillButton> {
  bool _hover = false;
  bool _down = false;

  (Color, Color, Color) get _colors => switch (widget.tone) {
        PillTone.purple =>
          (LandingColors.purple, LandingColors.purpleHover, Colors.white),
        PillTone.gold =>
          (LandingColors.gold, LandingColors.goldHover, Colors.white),
        PillTone.ink =>
          (LandingColors.ink, LandingColors.purpleDeep, Colors.white),
        PillTone.light =>
          (Colors.white, LandingColors.tone, LandingColors.ink),
        PillTone.ghost =>
          (LandingColors.tone, LandingColors.tone2, LandingColors.ink),
      };

  @override
  Widget build(BuildContext context) {
    final (bg, bgHover, fg) = _colors;
    final enabled = widget.onPressed != null && !widget.loading;
    final h = widget.large ? 56.0 : 44.0;
    final label = Text(
      widget.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.manrope(
        fontSize: widget.large ? 16.5 : 15,
        fontWeight: FontWeight.w700,
        color: fg,
        letterSpacing: -0.1,
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTapDown: enabled ? (_) => setState(() => _down = true) : null,
          onTapUp: enabled ? (_) => setState(() => _down = false) : null,
          onTapCancel: () => setState(() => _down = false),
          onTap: enabled ? widget.onPressed : null,
          child: FocusableActionDetector(
            enabled: enabled,
            actions: {
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (_) => widget.onPressed?.call(),
              ),
            },
            onShowFocusHighlight: (v) => setState(() => _hover = v),
            child: AnimatedScale(
              scale: _down ? 0.97 : 1,
              duration: const Duration(milliseconds: 110),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                height: h,
                width: widget.expand ? double.infinity : null,
                padding: EdgeInsets.symmetric(horizontal: widget.large ? 28 : 20),
                decoration: ShapeDecoration(
                  color: enabled
                      ? (_hover ? bgHover : bg)
                      : bg.withValues(alpha: 0.5),
                  shape: const StadiumBorder(),
                ),
                child: Row(
                  mainAxisSize:
                      widget.expand ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.loading)
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.2, color: fg),
                      )
                    else ...[
                      Flexible(child: label),
                      if (widget.icon != null) ...[
                        const SizedBox(width: 10),
                        AnimatedSlide(
                          offset: Offset(_hover ? 0.18 : 0, 0),
                          duration: const Duration(milliseconds: 160),
                          child: Icon(widget.icon, size: 18, color: fg),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A plain text link with a hover colour change.
class LandingLink extends StatefulWidget {
  const LandingLink(this.label,
      {required this.onTap,
      this.color = LandingColors.ink,
      this.hoverColor = LandingColors.purple,
      this.size = 15,
      super.key});
  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color hoverColor;
  final double size;

  @override
  State<LandingLink> createState() => _LandingLinkState();
}

class _LandingLinkState extends State<LandingLink> {
  bool _hover = false;
  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 140),
              style: GoogleFonts.manrope(
                fontSize: widget.size,
                fontWeight: FontWeight.w600,
                color: _hover ? widget.hoverColor : widget.color,
              ),
              child: Text(widget.label),
            ),
          ),
        ),
      ),
    );
  }
}

/// A photograph inside the motif: always a circle.
class CirclePhoto extends StatelessWidget {
  const CirclePhoto(this.asset,
      {required this.size, this.alignment = Alignment.center, this.semantic, super.key});
  final String asset;
  final double size;
  final Alignment alignment;
  final String? semantic;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: semantic,
      child: ClipOval(
        child: SizedBox(
          width: size,
          height: size,
          child: Image.asset(
            asset,
            fit: BoxFit.cover,
            alignment: alignment,
            errorBuilder: (_, __, ___) =>
                Container(color: LandingColors.tone2),
          ),
        ),
      ),
    );
  }
}

/// The circle as a list bullet, at text size.
class CircleBullet extends StatelessWidget {
  const CircleBullet(this.text,
      {this.color = LandingColors.purple,
      this.textColor = LandingColors.ink,
      super.key});
  final String text;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(text, style: LandingType.body(color: textColor))),
        ],
      ),
    );
  }
}

/// Rises and fades its child in once, the first time it scrolls into view.
/// Content is visible immediately when animations are disabled.
class Reveal extends StatefulWidget {
  const Reveal({required this.child, this.delay = Duration.zero, super.key});
  final Widget child;
  final Duration delay;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 620));
  ScrollPosition? _position;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _c.value = 1;
      _started = true;
      return;
    }
    _position?.removeListener(_check);
    _position = Scrollable.maybeOf(context)?.position;
    _position?.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (_started || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final screenH = MediaQuery.sizeOf(context).height;
    if (top < screenH * 0.92) {
      _started = true;
      _position?.removeListener(_check);
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(_c.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(0, 24 * (1 - t)), child: child),
        );
      },
      child: widget.child,
    );
  }
}

/// The ElitesCircle mark + wordmark, used in the nav and on the login screen.
class LandingWordmark extends StatelessWidget {
  const LandingWordmark({this.onDark = false, this.size = 20, super.key});
  final bool onDark;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipOval(
          child: Image.asset('assets/images/logo.png',
              width: size * 1.6,
              height: size * 1.6,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                    width: size * 1.6,
                    height: size * 1.6,
                    color: LandingColors.purple,
                  )),
        ),
        SizedBox(width: size * 0.5),
        Text(
          'ElitesCircle',
          style: GoogleFonts.fraunces(
            fontSize: size,
            fontWeight: FontWeight.w700,
            letterSpacing: -size * 0.03,
            color: onDark ? LandingColors.onDark : LandingColors.ink,
          ),
        ),
      ],
    );
  }
}
