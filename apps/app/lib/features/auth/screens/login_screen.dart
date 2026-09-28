import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_divider.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';
import 'package:elites_circle_app/state/auth/auth_providers.dart';
import 'package:elites_circle_app/state/auth/auth_state.dart';

/// Premium 2026 Login Screen — Aurora background, frosted glass card.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late final AnimationController _bgCtrl;
  late final AnimationController _entryCtrl;
  late final Animation<double> _logoScale;
  late final Animation<Offset> _cardSlide;
  late final Animation<double> _formFade;

  @override
  void initState() {
    super.initState();
    // Aurora background animation
    _bgCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 8))
      ..repeat(reverse: true);

    // Entry choreography
    _entryCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _logoScale = Tween<double>(begin: 0.7, end: 1.0).animate(
        CurvedAnimation(parent: _entryCtrl, curve: const Interval(0.0, 0.5, curve: Curves.elasticOut)));
    _cardSlide = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(
        CurvedAnimation(parent: _entryCtrl, curve: const Interval(0.2, 0.7, curve: Curves.easeOutCubic)));
    _formFade = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _entryCtrl, curve: const Interval(0.4, 1.0, curve: Curves.easeOut)));

    WidgetsBinding.instance.addPostFrameCallback((_) => _entryCtrl.forward());

    // Subscribe once in initState (never inside build) so navigation side
    // effects don't re-register on every rebuild.
    ref.listenManual<AuthState>(authStateNotifierProvider, (previous, next) {
      if (!mounted) return;
      if (next is AwaitingVerification) {
        ECSnackbar.show(context, message: 'Please confirm your email address before signing in.', type: ECSnackbarType.warning);
      } else if (next is AuthError) {
        ECSnackbar.show(context, message: next.message, type: ECSnackbarType.error);
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _bgCtrl.dispose();
    _entryCtrl.dispose();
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

  Future<void> _signInWithGoogle() async {
    // Route through the shared repository + notifier so loading state,
    // redirect URI, and error handling stay in one place.
    await ref.read(authStateNotifierProvider.notifier).signInWithGoogle();
    if (!mounted) return;
    final s = ref.read(authStateNotifierProvider);
    if (s is AuthError) {
      ECSnackbar.show(context, message: s.message, type: ECSnackbarType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateNotifierProvider);
    final isLoading = authState is AuthLoading;
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < AppBreakpoints.tablet;

    return Scaffold(
      body: Stack(
        children: [
          // ── Aurora animated background ────────────────────────────────────
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (_, __) {
              final t = _bgCtrl.value;
              return Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(math.cos(t * math.pi) * 0.5 - 0.5, -0.8),
                    end: Alignment(0.5, 1.0),
                    colors: [
                      Color.lerp(const Color(0xFF0D0515), const Color(0xFF1A0A2E), t)!,
                      Color.lerp(const Color(0xFF120E1E), const Color(0xFF0D1117), t)!,
                      const Color(0xFF07060D),
                    ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                ),
              );
            },
          ),

          // Purple glow blobs
          Positioned(top: -60, left: -60,
            child: IgnorePointer(child: AnimatedBuilder(animation: _bgCtrl, builder: (_, __) =>
              Transform.scale(scale: 0.9 + _bgCtrl.value * 0.15,
                child: Container(width: 280, height: 280,
                  decoration: BoxDecoration(shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: const Color(0xFF7C3AED).withValues(alpha: 0.25), blurRadius: 120, spreadRadius: 40)]),
                ),
              ),
            )),
          ),
          Positioned(bottom: -40, right: -40,
            child: IgnorePointer(child: AnimatedBuilder(animation: _bgCtrl, builder: (_, __) =>
              Transform.scale(scale: 0.85 + (1 - _bgCtrl.value) * 0.2,
                child: Container(width: 200, height: 200,
                  decoration: BoxDecoration(shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: const Color(0xFFB45309).withValues(alpha: 0.15), blurRadius: 100, spreadRadius: 30)]),
                ),
              ),
            )),
          ),

          // ── Content ───────────────────────────────────────────────────────
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 20 : 40,
                  vertical: 32,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Logo
                          ScaleTransition(
                            scale: _logoScale,
                            child: Column(
                              children: [
                                Container(
                                  width: 72, height: 72,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: AppShadows.purpleGlow(opacity: 0.5),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: Image.asset(
                                      'assets/images/logo.png',
                                      width: 72, height: 72,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        color: const Color(0xFF7C3AED),
                                        child: const Icon(Icons.shield_rounded, color: Colors.white, size: 36),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text('ElitesCircle', style: GoogleFonts.fraunces(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.8, color: Colors.white)),
                                const SizedBox(height: 4),
                                Text('Christian Discipleship & Mentorship Platform', style: GoogleFonts.manrope(fontSize: 13, color: Colors.white.withValues(alpha: 0.5), letterSpacing: 0.2)),
                              ],
                            ),
                          ),

                          const SizedBox(height: 32),

                          // Glass card
                          SlideTransition(
                            position: _cardSlide,
                            child: FadeTransition(
                              opacity: _formFade,
                              child: Container(
                                padding: const EdgeInsets.all(28),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(AppRadius.xl),
                                  color: const Color(0xFF16112A).withValues(alpha: 0.75),
                                  border: Border.all(color: const Color(0x22FFFFFF), width: 1),
                                  boxShadow: [
                                    BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 40, offset: const Offset(0, 20)),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Text('Welcome back', style: GoogleFonts.fraunces(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.4)),
                                    const SizedBox(height: 4),
                                    Text('Sign in to your mentorship portal', style: GoogleFonts.manrope(fontSize: 13, color: Colors.white.withValues(alpha: 0.55))),
                                    const SizedBox(height: 24),

                                    // Email
                                    ECTextField(
                                      controller: _emailController,
                                      label: 'Email Address',
                                      hint: 'name@example.com',
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                      prefixIcon: const Icon(Icons.email_outlined, size: 18),
                                      validator: (v) {
                                        if (v == null || v.trim().isEmpty) return 'Please enter your email';
                                        if (!v.contains('@')) return 'Enter a valid email address';
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 12),

                                    // Password
                                    ECTextField(
                                      controller: _passwordController,
                                      label: 'Password',
                                      hint: '••••••••',
                                      obscureText: true,
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) => _submit(),
                                      prefixIcon: const Icon(Icons.lock_outline, size: 18),
                                      validator: (v) {
                                        if (v == null || v.isEmpty) return 'Please enter your password';
                                        return null;
                                      },
                                    ),

                                    // Forgot password
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: () => context.push(RouteNames.forgotPassword),
                                        style: TextButton.styleFrom(
                                          foregroundColor: const Color(0xFF8B5CF6),
                                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                          textStyle: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w500),
                                        ),
                                        child: const Text('Forgot password?'),
                                      ),
                                    ),

                                    const SizedBox(height: 8),

                                    // Sign in CTA
                                    ECButton(
                                      label: 'Sign In',
                                      isLoading: isLoading,
                                      onPressed: _submit,
                                      fullWidth: true,
                                      size: ECButtonSize.large,
                                    ),

                                    const SizedBox(height: 12),
                                    ECButton(
                                      label: 'Continue with Google',
                                      icon: Icons.g_mobiledata_rounded,
                                      variant: ECButtonVariant.secondary,
                                      isLoading: isLoading,
                                      onPressed:
                                          isLoading ? null : _signInWithGoogle,
                                      fullWidth: true,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Sign up link
                          FadeTransition(
                            opacity: _formFade,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text("Don't have an account? ", style: GoogleFonts.manrope(fontSize: 13, color: Colors.white.withValues(alpha: 0.45))),
                                GestureDetector(
                                  onTap: () => context.go(RouteNames.signup),
                                  child: Text('Sign Up', style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF8B5CF6))),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
