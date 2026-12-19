import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/features/auth/widgets/auth_shell.dart';
import 'package:elites_circle_app/features/landing/widgets/landing_kit.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/state/auth/auth_providers.dart';
import 'package:elites_circle_app/state/auth/auth_state.dart';

/// Sign-in screen, in the public site's language (see [AuthShell]).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Subscribe once in initState (never inside build) so navigation side
    // effects don't re-register on every rebuild.
    ref.listenManual<AuthState>(authStateNotifierProvider, (previous, next) {
      if (!mounted) return;
      if (next is AwaitingVerification) {
        ECSnackbar.show(context,
            message: 'Please confirm your email address before signing in.',
            type: ECSnackbarType.warning);
      } else if (next is AuthError) {
        ECSnackbar.show(context,
            message: next.message, type: ECSnackbarType.error);
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      ref.read(authStateNotifierProvider.notifier).signIn(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authStateNotifierProvider) is AuthLoading;

    return AuthShell(
      title: 'Welcome back',
      subtitle: 'Sign in to continue with your circle.',
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthField(
                controller: _emailController,
                label: 'Email',
                hint: 'name@example.com',
                icon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Enter the email you signed up with.';
                  }
                  if (!v.contains('@')) return 'That email doesn’t look right yet.';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              AuthField(
                controller: _passwordController,
                label: 'Password',
                hint: 'Your password',
                icon: Icons.lock_outline_rounded,
                obscure: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => _submit(),
                trailingLabel: LandingLink(
                  'Forgot password?',
                  size: 14.5,
                  color: LandingColors.purple,
                  hoverColor: LandingColors.purpleHover,
                  onTap: () => context.push(RouteNames.forgotPassword),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Enter your password.' : null,
              ),
              const SizedBox(height: 32),
              PillButton(
                label: 'Sign in',
                large: true,
                expand: true,
                loading: isLoading,
                icon: Icons.arrow_forward_rounded,
                onPressed: _submit,
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: LandingColors.tone,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('New to ElitesCircle?',
                          style: LandingType.body(size: 16)),
                    ),
                    LandingLink(
                      'Create an account',
                      color: LandingColors.purple,
                      hoverColor: LandingColors.purpleHover,
                      onTap: () => context.go(RouteNames.signup),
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
