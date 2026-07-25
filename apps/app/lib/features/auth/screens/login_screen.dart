import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'package:go_router/go_router.dart';
import 'package:kingdom_mentor_app/core/router/route_names.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_divider.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_snackbar.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_text_field.dart';
import 'package:kingdom_mentor_app/state/auth/auth_providers.dart';
import 'package:kingdom_mentor_app/state/auth/auth_state.dart';

/// User Login Screen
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

  void _quickLogin(String email, String password, String role, String name) {
    setState(() {
      _emailController.text = email;
      _passwordController.text = password;
    });

    ref.read(authStateNotifierProvider.notifier).loginAsDemo(
          email: email,
          role: role,
          displayName: name,
        );
  }

  Future<void> _signInWithGoogle() async {
    try {
      final res = await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: kIsWeb ? null : 'io.supabase.elitescircle://login-callback',
      );
      if (!res) {
        if (mounted) {
          ECSnackbar.show(
            context,
            message: 'Google Sign-In is not enabled yet in your Supabase Dashboard. Please use Email or Demo login.',
            type: ECSnackbarType.error,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(
          context,
          message: 'Google Sign-In is not enabled in Supabase Dashboard yet.',
          type: ECSnackbarType.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateNotifierProvider);
    final isLoading = authState is AuthLoading;

    ref.listen<AuthState>(authStateNotifierProvider, (previous, next) {
      if (next is AuthError) {
        ECSnackbar.show(
          context,
          message: next.message,
          type: ECSnackbarType.error,
        );
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.workspace_premium_rounded,
                            size: 56,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Welcome to ElitesCircle',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Sign in to access your executive leadership portal',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.7),
                          ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    ECTextField(
                      controller: _emailController,
                      label: 'Email Address',
                      hint: 'name@example.com',
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      prefixIcon: const Icon(Icons.email_outlined),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!value.contains('@')) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ECTextField(
                      controller: _passwordController,
                      label: 'Password',
                      hint: '••••••••',
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      prefixIcon: const Icon(Icons.lock_outline),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => context.push(RouteNames.forgotPassword),
                        child: const Text('Forgot Password?'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ECButton(
                      label: 'Sign In',
                      isLoading: isLoading,
                      onPressed: _submit,
                      fullWidth: true,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ECButton(
                      label: 'Sign In with Google',
                      variant: ECButtonVariant.secondary,
                      onPressed: _signInWithGoogle,
                      fullWidth: true,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ECButton(
                      label: 'Continue with Google',
                      icon: Icons.g_mobiledata_rounded,
                      variant: ECButtonVariant.ghost,
                      fullWidth: true,
                      onPressed: () {
                        ref.read(authStateNotifierProvider.notifier).signInWithGoogle();
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const ECDivider(label: 'Quick Demo Test Logins'),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ActionChip(
                          avatar: const Icon(Icons.school, size: 16),
                          label: const Text('Student Demo'),
                          onPressed: () => _quickLogin(
                            'student@elitescircle.com',
                            'Password123!',
                            'student',
                            'Alex Johnson',
                          ),
                        ),
                        ActionChip(
                          avatar: const Icon(Icons.stars, size: 16),
                          label: const Text('Mentor Demo'),
                          onPressed: () => _quickLogin(
                            'mentor@elitescircle.com',
                            'Password123!',
                            'mentor',
                            'Dr. Sarah Vance',
                          ),
                        ),
                        ActionChip(
                          avatar: const Icon(Icons.admin_panel_settings, size: 16),
                          label: const Text('Admin Demo'),
                          onPressed: () => _quickLogin(
                            'admin@elitescircle.com',
                            'Password123!',
                            'admin',
                            'Platform Admin',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const ECDivider(label: 'Or'),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        GestureDetector(
                          onTap: () => context.push(RouteNames.signup),
                          child: Text(
                            'Sign Up',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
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
