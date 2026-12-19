import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/features/auth/widgets/auth_shell.dart';
import 'package:elites_circle_app/features/landing/widgets/landing_kit.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/state/auth/auth_providers.dart';
import 'package:elites_circle_app/state/auth/auth_state.dart';

/// User registration (disciple by default, or mentor applicant).
///
/// Accepts `?role=mentor|student` and `?email=` so the landing page can send
/// visitors here with their choice already made.
class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({this.initialRole, this.initialEmail, super.key});

  final String? initialRole;
  final String? initialEmail;

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  late final _emailController =
      TextEditingController(text: widget.initialEmail ?? '');
  final _passwordController = TextEditingController();
  late String _selectedRole =
      widget.initialRole == 'mentor' ? 'mentor' : 'student';

  @override
  void initState() {
    super.initState();
    // Subscribe once in initState (never inside build).
    ref.listenManual<AuthState>(authStateNotifierProvider, (previous, next) {
      if (!mounted) return;
      if (next is AwaitingVerification) {
        ECSnackbar.show(
          context,
          message:
              'Account created! Please check ${next.email} to confirm your account.',
          type: ECSnackbarType.success,
        );
      } else if (next is AuthError) {
        ECSnackbar.show(context,
            message: next.message, type: ECSnackbarType.error);
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      ref.read(authStateNotifierProvider.notifier).signUp(
            email: _emailController.text.trim(),
            password: _passwordController.text,
            displayName: _nameController.text.trim(),
            role: _selectedRole,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authStateNotifierProvider) is AuthLoading;
    final mentor = _selectedRole == 'mentor';

    return AuthShell(
      mentor: mentor,
      title: mentor ? 'Apply to mentor' : 'Join ElitesCircle',
      subtitle: mentor
          ? 'Create your account, then tell us about your ministry for verification.'
          : 'Free for disciples. It takes about a minute.',
      photo: mentor
          ? 'assets/images/landing/mentor_live.jpg'
          : 'assets/images/landing/cohort_study.jpg',
      photoLabel: mentor
          ? 'A pastor teaching a live class from his desk'
          : 'Students studying scripture together outdoors',
      statement: mentor
          ? 'Gather your circle. Teach, pray and walk with them in one place.'
          : 'Find a mentor you trust and a circle that grows with you.',
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _RolePicker(
                value: _selectedRole,
                onChanged: (r) => setState(() => _selectedRole = r),
              ),
              const SizedBox(height: 28),
              AuthField(
                controller: _nameController,
                label: 'Full name',
                hint: 'How should we call you?',
                icon: Icons.person_outline_rounded,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter your name.'
                    : null,
              ),
              const SizedBox(height: 20),
              AuthField(
                controller: _emailController,
                label: 'Email',
                hint: 'name@example.com',
                icon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Enter your email.';
                  if (!v.contains('@')) return 'That email doesn’t look right yet.';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              AuthField(
                controller: _passwordController,
                label: 'Password',
                hint: 'At least 8 characters',
                icon: Icons.lock_outline_rounded,
                obscure: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onSubmitted: (_) => _submit(),
                validator: (v) => (v == null || v.length < 8)
                    ? 'Use at least 8 characters.'
                    : null,
              ),
              const SizedBox(height: 32),
              PillButton(
                label: mentor ? 'Create mentor account' : 'Create my account',
                tone: mentor ? PillTone.gold : PillTone.purple,
                large: true,
                expand: true,
                loading: isLoading,
                icon: Icons.arrow_forward_rounded,
                onPressed: _submit,
              ),
              const SizedBox(height: 16),
              Text(
                'By creating an account you agree to our terms of service and privacy policy.',
                style: LandingType.small(),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: LandingColors.tone,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('Already have an account?',
                          style: LandingType.body(size: 16)),
                    ),
                    LandingLink(
                      'Sign in',
                      color: LandingColors.purple,
                      hoverColor: LandingColors.purpleHover,
                      onTap: () => context.go(RouteNames.login),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RolePicker extends StatelessWidget {
  const _RolePicker({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget seg(String role, String label, Color color) {
      final on = value == role;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          label: label,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onChanged(role);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                height: 48,
                padding: const EdgeInsets.only(left: 6, right: 12),
                decoration: ShapeDecoration(
                  color: on ? Colors.white : Colors.transparent,
                  shape: const StadiumBorder(),
                ),
                child: Row(children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                        color: on ? color : LandingColors.tone2,
                        shape: BoxShape.circle),
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: on ? 1 : 0,
                      child: const Icon(Icons.check_rounded,
                          color: Colors.white, size: 18),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.manrope(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: on ? LandingColors.ink : LandingColors.muted)),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const ShapeDecoration(
          color: LandingColors.tone, shape: StadiumBorder()),
      child: Row(children: [
        seg('student', 'I want to grow', LandingColors.purple),
        seg('mentor', 'I want to lead', LandingColors.gold),
      ]),
    );
  }
}
