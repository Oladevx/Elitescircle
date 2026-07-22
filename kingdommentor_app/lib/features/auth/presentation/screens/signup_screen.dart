import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:go_router/go_router.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authRepo = ref.read(authRepositoryProvider);
      await authRepo.signUpWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        fullName: _nameController.text.trim(),
      );
      if (mounted) {
        context.go('/profile');
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '').replaceAll('AuthApiException(message: ', '').replaceAll(')', '');
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() {
      _isGoogleLoading = true;
      _errorMessage = null;
    });

    try {
      final authRepo = ref.read(authRepositoryProvider);
      await authRepo.signInWithGoogle();
    } catch (e) {
      setState(() {
        _errorMessage = 'Google sign-in error: $e';
      });
    } finally {
      if (mounted) {
        setState(() => _isGoogleLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              constraints: BoxConstraints(maxWidth: isDesktop ? 980 : 460),
              decoration: BoxDecoration(
                color: AppTheme.cardNavy,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: AppTheme.glassBorder, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.6),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.all(isDesktop ? 48 : 28),
                child: isDesktop ? _buildWebDesktopLayout() : _buildForm(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWebDesktopLayout() {
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: AppTheme.goldGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: AppTheme.primaryGold.withOpacity(0.4), blurRadius: 20),
                    ],
                  ),
                  child: const Icon(Icons.stars_rounded, size: 48, color: Colors.black),
                ),
                const SizedBox(height: 24),
                Text(
                  'Join KingdomMentor',
                  style: GoogleFonts.outfit(
                    fontSize: 38,
                    fontWeight: FontWeight.extrabold,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Step into your divine calling as a Kingdom Disciple or Mentor.',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: AppTheme.textMuted,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(width: 1, height: 420, color: AppTheme.glassBorder),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 32),
            child: _buildForm(),
          ),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Create Account',
            style: GoogleFonts.outfit(
              fontSize: 30,
              fontWeight: FontWeight.extrabold,
              color: AppTheme.textLight,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Sign up to access discipleship programs or apply as a mentor.',
            style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 14),
          ),
          const SizedBox(height: 24),

          // Google / Gmail Sign In Button
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              backgroundColor: AppTheme.surfaceNavy,
              foregroundColor: AppTheme.textLight,
              side: const BorderSide(color: AppTheme.glassBorder, width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: _isGoogleLoading ? null : _handleGoogleSignIn,
            icon: _isGoogleLoading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryGold))
                : const Icon(Icons.g_mobiledata_rounded, color: AppTheme.primaryGold, size: 28),
            label: Text('Sign up with Google / Gmail', style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold)),
          ),

          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(child: Divider(color: AppTheme.surfaceNavy)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('OR CREATE EMAIL ACCOUNT', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
              ),
              const Expanded(child: Divider(color: AppTheme.surfaceNavy)),
            ],
          ),
          const SizedBox(height: 20),

          if (_errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.errorRed.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.errorRed),
              ),
              child: Text(
                _errorMessage!,
                style: GoogleFonts.inter(color: AppTheme.errorRed, fontSize: 13),
              ),
            ),
            const SizedBox(height: 16),
          ],

          TextFormField(
            controller: _nameController,
            style: const TextStyle(color: AppTheme.textLight),
            decoration: const InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person_outline, color: AppTheme.primaryGold),
            ),
            validator: (val) => (val == null || val.trim().isEmpty) ? 'Full name is required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: AppTheme.textLight),
            decoration: const InputDecoration(
              labelText: 'Email Address',
              prefixIcon: Icon(Icons.email_outlined, color: AppTheme.primaryGold),
            ),
            validator: (val) => (val == null || !val.contains('@')) ? 'Enter a valid email' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            obscureText: true,
            style: const TextStyle(color: AppTheme.textLight),
            decoration: const InputDecoration(
              labelText: 'Password',
              prefixIcon: Icon(Icons.lock_outline, color: AppTheme.primaryGold),
            ),
            validator: (val) => (val == null || val.length < 6) ? 'Password must be at least 6 characters' : null,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _isLoading ? null : _handleSignup,
            child: _isLoading
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                : const Text('Create Account'),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Already have an account? ', style: TextStyle(color: AppTheme.textMuted)),
              GestureDetector(
                onTap: () => context.go('/login'),
                child: const Text('Sign In', style: TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
