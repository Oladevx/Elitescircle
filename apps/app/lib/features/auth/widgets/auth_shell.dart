import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/features/landing/widgets/landing_kit.dart';

/// Shared layout for the sign-in and sign-up screens, in the public site's
/// language: a flat colour field carrying the circle and one photograph on
/// the left, the form on the page ground on the right. On a phone the field
/// becomes a short band with the round photograph overlapping its edge.
class AuthShell extends StatelessWidget {
  const AuthShell({
    required this.title,
    required this.subtitle,
    required this.child,
    this.photo = 'assets/images/landing/hero_group.jpg',
    this.photoLabel = 'A small group studying the Bible together',
    this.statement = 'Discipleship has always happened in small circles. '
        'Yours is here.',
    this.mentor = false,
    super.key,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final String photo;
  final String photoLabel;
  final String statement;

  /// Gold field instead of purple — used when signing up as a mentor.
  final bool mentor;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 960;
    final field = mentor ? LandingColors.gold : LandingColors.purple;
    final deep = mentor ? LandingColors.goldHover : LandingColors.purpleDeep;

    final form = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: LandingType.heading(wide ? 44 : 34)),
          ),
          const SizedBox(height: 10),
          Text(subtitle, style: LandingType.body(color: LandingColors.muted)),
          SizedBox(height: wide ? 36 : 28),
          child,
        ],
      ),
    );

    if (wide) {
      final panelW = size.width * 0.46;
      final d = size.height * 1.05;
      final p = math.min(panelW * 0.62, size.height * 0.48);
      return Theme(
        data: Theme.of(context).copyWith(brightness: Brightness.light),
        child: Scaffold(
          backgroundColor: LandingColors.ground,
          body: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                width: panelW,
                color: field,
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    // The motif: one enormous circle, cropped by the panel.
                    Positioned(
                      left: -d * 0.38,
                      bottom: -d * 0.46,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        width: d,
                        height: d,
                        decoration:
                            BoxDecoration(color: deep, shape: BoxShape.circle),
                      ),
                    ),
                    Positioned(
                      left: 48,
                      top: 36,
                      child: Semantics(
                        link: true,
                        label: 'Back to home',
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () => context.go('/landing'),
                            child: const LandingWordmark(size: 20, onDark: true),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: panelW * 0.12,
                      top: size.height * 0.16,
                      child: CirclePhoto(photo,
                          size: p, semantic: photoLabel),
                    ),
                    Positioned(
                      left: 48,
                      right: 48,
                      bottom: 48,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: Text(
                          statement,
                          style: LandingType.statement(28,
                              color: LandingColors.onDark),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 48, vertical: 48),
                      child: form,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Phone: a short band of colour, the round photo overlapping its edge.
    final w = size.width;
    const bandH = 168.0;
    const p = 116.0;
    return Theme(
      data: Theme.of(context).copyWith(brightness: Brightness.light),
      child: Scaffold(
        backgroundColor: LandingColors.ground,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: bandH + p / 2,
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      height: bandH,
                      color: field,
                    ),
                    Positioned(
                      right: -w * 0.35,
                      top: -w * 0.55,
                      child: Container(
                        width: w * 0.95,
                        height: w * 0.95,
                        decoration:
                            BoxDecoration(color: deep, shape: BoxShape.circle),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      top: MediaQuery.paddingOf(context).top + 20,
                      child: Semantics(
                        link: true,
                        label: 'Back to home',
                        child: GestureDetector(
                          onTap: () => context.go('/landing'),
                          child: const LandingWordmark(size: 18, onDark: true),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                            color: LandingColors.ground, shape: BoxShape.circle),
                        child: CirclePhoto(photo,
                            size: p, semantic: photoLabel),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
                child: form,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Form field in the public site's language: a filled pill, label above,
/// a 2px accent ring on focus, errors in plain words underneath.
class AuthField extends StatefulWidget {
  const AuthField({
    required this.controller,
    required this.label,
    this.hint,
    this.icon,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.validator,
    this.autofillHints,
    this.trailingLabel,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;
  final Iterable<String>? autofillHints;

  /// Optional widget at the right of the label row (e.g. "Forgot password?").
  final Widget? trailingLabel;

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  late bool _hidden = widget.obscure;

  OutlineInputBorder _b(Color c, double w) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(999),
        borderSide: w == 0 ? BorderSide.none : BorderSide(color: c, width: w),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [
          Expanded(
            child: Text(widget.label,
                style: LandingType.small(
                    color: LandingColors.ink, weight: FontWeight.w700)),
          ),
          if (widget.trailingLabel != null) widget.trailingLabel!,
        ]),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          obscureText: _hidden,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          onFieldSubmitted: widget.onSubmitted,
          validator: widget.validator,
          autofillHints: widget.autofillHints,
          cursorColor: LandingColors.purple,
          style: GoogleFonts.manrope(
              fontSize: 16.5,
              fontWeight: FontWeight.w600,
              color: LandingColors.ink),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: GoogleFonts.manrope(
                fontSize: 16.5,
                fontWeight: FontWeight.w500,
                color: LandingColors.muted),
            filled: true,
            fillColor: LandingColors.tone,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            prefixIcon: widget.icon == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(left: 18, right: 10),
                    child: Icon(widget.icon,
                        size: 20, color: LandingColors.muted),
                  ),
            prefixIconConstraints:
                const BoxConstraints(minWidth: 0, minHeight: 0),
            suffixIcon: widget.obscure
                ? Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: IconButton(
                      tooltip: _hidden ? 'Show password' : 'Hide password',
                      icon: Icon(
                        _hidden
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                        color: LandingColors.muted,
                      ),
                      onPressed: () => setState(() => _hidden = !_hidden),
                    ),
                  )
                : null,
            border: _b(Colors.transparent, 0),
            enabledBorder: _b(Colors.transparent, 0),
            focusedBorder: _b(LandingColors.purple, 2),
            errorBorder: _b(const Color(0xFFB42318), 1.5),
            focusedErrorBorder: _b(const Color(0xFFB42318), 2),
            errorStyle: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFB42318)),
            errorMaxLines: 2,
          ),
        ),
      ],
    );
  }
}
