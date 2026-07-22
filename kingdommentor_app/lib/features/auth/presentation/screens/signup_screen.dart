import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/core/widgets/animated_gradient_background.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:go_router/go_router.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  bool _showPassword = false;
  bool _showConfirm = false;
  bool _agreedToTerms = false;
  String? _errorMessage;
  bool _signedUp = false;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));
    _fadeController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  // Password strength 0-3
  int _passwordStrength(String pw) {
    int score = 0;
    if (pw.length >= 8) score++;
    if (pw.contains(RegExp(r'[A-Z]'))) score++;
    if (pw.contains(RegExp(r'[0-9]'))) score++;
    if (pw.contains(RegExp(r'[!@#\$&*~]'))) score++;
    return score;
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreedToTerms) {
      setState(() => _errorMessage = 'Please agree to the Terms of Service to continue.');
      return;
    }
    setState(() { _isLoading = true; _errorMessage = null; });
    try {
      await ref.read(authRepositoryProvider).signUpWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        fullName: _nameController.text.trim(),
      );
      if (mounted) setState(() { _signedUp = true; _isLoading = false; });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString()
            .replaceAll('Exception: ', '')
            .replaceAll('AuthApiException(message: ', '')
            .replaceAll(')', '')
            .trim();
      });
    } finally {
      if (mounted && !_signedUp) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() { _isGoogleLoading = true; _errorMessage = null; });
    try {
      await ref.read(authRepositoryProvider).signInWithGoogle();
    } catch (e) {
      setState(() => _errorMessage = 'Google sign-up failed. Please try again.');
    } finally {
      if (mounted) setState(() => _isGoogleLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      body: AnimatedGradientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: Container(
                    constraints: BoxConstraints(maxWidth: isDesktop ? 960 : 460),
                    decoration: BoxDecoration(
                      color: AppTheme.cardNavy.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: AppTheme.glassBorderBright, width: 1),
                      boxShadow: AppTheme.cardShadow,
                    ),
                    child: AnimatedSize(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeInOut,
                      child: Padding(
                        padding: EdgeInsets.all(isDesktop ? 48 : 28),
                        child: _signedUp
                            ? _buildSuccessState()
                            : (isDesktop ? _buildDesktopLayout() : _buildForm()),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessState() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.successGreen.withOpacity(0.15),
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.successGreen.withOpacity(0.4)),
          ),
          child: const Icon(Icons.mark_email_read_outlined, color: AppTheme.successGreen, size: 52),
        ),
        const SizedBox(height: 24),
        Text('Check Your Email!', style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w800, color: AppTheme.textLight)),
        const SizedBox(height: 12),
        Text(
          'We sent a confirmation link to\n${_emailController.text.trim()}\n\nClick the link to activate your account, then sign in.',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 15, height: 1.7),
        ),
        const SizedBox(height: 28),
        ElevatedButton(
          onPressed: () => context.go('/login'),
          child: const Text('Go to Sign In'),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => context.go('/home'),
          child: Text('Browse Programs First', style: GoogleFonts.inter(color: AppTheme.textMuted)),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: _buildBrandingPanel()),
        Container(width: 1, height: 520, color: AppTheme.glassBorder),
        Expanded(child: Padding(padding: const EdgeInsets.only(left: 48), child: _buildForm())),
      ],
    );
  }

  Widget _buildBrandingPanel() {
    return Padding(
      padding: const EdgeInsets.only(right: 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppTheme.goldGradient,
              shape: BoxShape.circle,
              boxShadow: AppTheme.goldGlow,
            ),
            child: const Icon(Icons.stars_rounded, size: 48, color: Colors.black),
          ),
          const SizedBox(height: 24),
          Text('Join ElitesCircle', style: GoogleFonts.outfit(fontSize: 36, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.5)),
          const SizedBox(height: 12),
          Text(
            'Step into your divine calling as a Kingdom disciple or mentor. Connect, learn, and grow with purpose.',
            style: GoogleFonts.inter(fontSize: 15, color: AppTheme.textMuted, height: 1.7),
          ),
          const SizedBox(height: 28),
          ...[
            ('Free to join, access select programs', Icons.check_circle),
            ('Earn official discipleship certificates', Icons.workspace_premium),
            ('Connect with global Kingdom leaders', Icons.public),
          ].map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(children: [
              Icon(item.$2, color: AppTheme.primaryGold, size: 18),
              const SizedBox(width: 12),
              Text(item.$1, style: GoogleFonts.inter(color: AppTheme.textLight, fontWeight: FontWeight.w500, fontSize: 14)),
            ]),
          )),
        ],
      ),
    );
  }

  Widget _buildForm() {
    final pw = _passwordController.text;
    final strength = _passwordStrength(pw);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Create Account', style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w800, color: AppTheme.textLight)),
          const SizedBox(height: 6),
          Text('Join thousands of Kingdom disciples worldwide', style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 14)),
          const SizedBox(height: 24),

          // Google signup
          _buildGoogleButton(),
          const SizedBox(height: 20),

          Row(children: [
            const Expanded(child: Divider(color: AppTheme.glassBorder)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text('or sign up with email', style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted)),
            ),
            const Expanded(child: Divider(color: AppTheme.glassBorder)),
          ]),
          const SizedBox(height: 20),

          if (_errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppTheme.errorRed.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.errorRed.withOpacity(0.5)),
              ),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.error_outline, color: AppTheme.errorRed, size: 18),
                const SizedBox(width: 10),
                Expanded(child: Text(_errorMessage!, style: GoogleFonts.inter(color: AppTheme.textLight, fontSize: 13, height: 1.4))),
              ]),
            ),
          ],

          TextFormField(
            controller: _nameController,
            style: const TextStyle(color: AppTheme.textLight),
            decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline)),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Full name is required' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: AppTheme.textLight),
            decoration: const InputDecoration(labelText: 'Email Address', prefixIcon: Icon(Icons.email_outlined)),
            validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email address' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _passwordController,
            obscureText: !_showPassword,
            style: const TextStyle(color: AppTheme.textLight),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                onPressed: () => setState(() => _showPassword = !_showPassword),
              ),
            ),
            validator: (v) => (v == null || v.length < 6) ? 'Minimum 6 characters required' : null,
          ),

          // Password strength indicator
          if (pw.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(children: [
              ...List.generate(4, (i) => Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 4,
                  margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: i < strength
                        ? [AppTheme.errorRed, AppTheme.warningAmber, AppTheme.accentBlue, AppTheme.successGreen][strength - 1]
                        : AppTheme.surfaceNavy,
                  ),
                ),
              )),
              const SizedBox(width: 10),
              Text(
                ['', 'Weak', 'Fair', 'Good', 'Strong'][strength],
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: strength < 2 ? AppTheme.errorRed : strength < 3 ? AppTheme.warningAmber : AppTheme.successGreen,
                ),
              ),
            ]),
          ],

          const SizedBox(height: 14),
          TextFormField(
            controller: _confirmController,
            obscureText: !_showConfirm,
            style: const TextStyle(color: AppTheme.textLight),
            decoration: InputDecoration(
              labelText: 'Confirm Password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(_showConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                onPressed: () => setState(() => _showConfirm = !_showConfirm),
              ),
            ),
            validator: (v) => v != _passwordController.text ? 'Passwords do not match' : null,
          ),
          const SizedBox(height: 18),

          // Terms checkbox
          Row(children: [
            Checkbox(
              value: _agreedToTerms,
              onChanged: (v) => setState(() => _agreedToTerms = v ?? false),
              activeColor: AppTheme.primaryGold,
              checkColor: Colors.black,
              side: const BorderSide(color: AppTheme.textMuted),
            ),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 13),
                  children: [
                    const TextSpan(text: 'I agree to the '),
                    TextSpan(
                      text: 'Terms of Service',
                      style: const TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold),
                    ),
                    const TextSpan(text: ' and '),
                    TextSpan(
                      text: 'Privacy Policy',
                      style: const TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ]),
          const SizedBox(height: 20),

          // Create Account button
          _buildCreateButton(),
          const SizedBox(height: 20),

          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('Already have an account? ', style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 14)),
            GestureDetector(
              onTap: () => context.go('/login'),
              child: Text('Sign In', style: GoogleFonts.outfit(color: AppTheme.primaryGold, fontWeight: FontWeight.bold, fontSize: 14)),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildGoogleButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _isGoogleLoading ? null : _handleGoogleSignIn,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: AppTheme.surfaceNavy,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.glassBorderBright, width: 1),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (_isGoogleLoading)
              const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryGold))
            else ...[
              Container(
                width: 22, height: 22,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Center(child: Text('G', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF4285F4)))),
              ),
            ],
            const SizedBox(width: 12),
            Text('Continue with Google', style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
          ]),
        ),
      ),
    );
  }

  Widget _buildCreateButton() {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        gradient: AppTheme.goldGradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: _isLoading ? [] : AppTheme.goldGlow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isLoading ? null : _handleSignup,
          borderRadius: BorderRadius.circular(14),
          child: Center(
            child: _isLoading
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2.5))
                : Text('Create Account', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black)),
          ),
        ),
      ),
    );
  }
}
