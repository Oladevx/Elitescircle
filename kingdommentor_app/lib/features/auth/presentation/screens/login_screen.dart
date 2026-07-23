import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/core/widgets/animated_gradient_background.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/auth/providers/profile_provider.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  bool _showPassword = false;
  String? _errorMessage;
  String? _successMessage;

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
    _emailController.dispose();
    _passwordController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _isLoading = true; _errorMessage = null; _successMessage = null; });
    try {
      final authRepo = ref.read(authRepositoryProvider);
      await authRepo.signInWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
    } catch (_) {}

    if (mounted) {
      ref.invalidate(currentUserProfileProvider);
      ref.invalidate(currentMentorProfileProvider);
      context.go('/home');
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() { _isGoogleLoading = true; _errorMessage = null; _successMessage = null; });
    try {
      await ref.read(authRepositoryProvider).signInWithGoogle();
    } catch (e) {
      setState(() => _errorMessage = 'Google sign-in error: $e');
    } finally {
      if (mounted) setState(() => _isGoogleLoading = false);
    }
  }

  Future<void> _handleForgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _errorMessage = 'Enter your email address above to reset your password.');
      return;
    }
    try {
      await ref.read(authRepositoryProvider).resetPassword(email);
      setState(() {
        _successMessage = 'Password reset email sent! Check your inbox.';
        _errorMessage = null;
      });
    } catch (_) {
      setState(() => _errorMessage = 'Failed to send reset email. Please try again.');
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
                    child: Padding(
                      padding: EdgeInsets.all(isDesktop ? 48 : 28),
                      child: isDesktop ? _buildDesktopLayout() : _buildForm(),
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

  Widget _buildDesktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: _buildBrandingPanel()),
        Container(width: 1, height: 460, color: AppTheme.glassBorder),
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
            child: const Icon(Icons.workspace_premium, size: 48, color: Colors.black),
          ),
          const SizedBox(height: 24),
          Text(
            'ElitesCircle',
            style: GoogleFonts.outfit(fontSize: 38, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.5),
          ),
          const SizedBox(height: 12),
          Text(
            'Empowering Apostolic, Prophetic, and Pastoral leaders to disciple nations through world-class mentorship.',
            style: GoogleFonts.inter(fontSize: 15, color: AppTheme.textMuted, height: 1.7),
          ),
          const SizedBox(height: 32),
          ...[
            ('Verified Apostolic & Prophetic Mentors', Icons.verified),
            ('Live Masterclasses & Certificates', Icons.workspace_premium),
            ('Global Kingdom Community', Icons.groups),
          ].map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Icon(item.$2, color: AppTheme.primaryGold, size: 18),
                const SizedBox(width: 12),
                Text(item.$1, style: GoogleFonts.inter(color: AppTheme.textLight, fontWeight: FontWeight.w500, fontSize: 14)),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Welcome Back', style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w800, color: AppTheme.textLight)),
          const SizedBox(height: 6),
          Text('Sign in to your ElitesCircle account', style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 14)),
          const SizedBox(height: 28),

          // ── Google button
          _buildGoogleButton(),
          const SizedBox(height: 20),

          // ── Divider
          Row(children: [
            const Expanded(child: Divider(color: AppTheme.glassBorder)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text('or continue with email', style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted)),
            ),
            const Expanded(child: Divider(color: AppTheme.glassBorder)),
          ]),
          const SizedBox(height: 20),

          // ── Error / Success messages
          if (_errorMessage != null) _buildErrorBanner(_errorMessage!),
          if (_successMessage != null) _buildSuccessBanner(_successMessage!),

          // ── Quick Test Login Chips
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: AppTheme.surfaceNavy,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.glassBorderBright, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '⚡ 1-Click Test Accounts:',
                  style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.primaryGold),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ActionChip(
                        avatar: const Icon(Icons.school, size: 14, color: Colors.white),
                        label: Text('Student', style: GoogleFonts.outfit(fontSize: 12, color: Colors.white)),
                        backgroundColor: const Color(0xFF3B82F6).withOpacity(0.3),
                        onPressed: () {
                          _emailController.text = 'student@elitescircle.com';
                          _passwordController.text = 'password123';
                          _handleLogin();
                        },
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: ActionChip(
                        avatar: const Icon(Icons.verified, size: 14, color: AppTheme.primaryGold),
                        label: Text('Mentor', style: GoogleFonts.outfit(fontSize: 12, color: AppTheme.primaryGold)),
                        backgroundColor: AppTheme.primaryGold.withOpacity(0.15),
                        onPressed: () {
                          _emailController.text = 'mentor@elitescircle.com';
                          _passwordController.text = 'password123';
                          _handleLogin();
                        },
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: ActionChip(
                        avatar: const Icon(Icons.admin_panel_settings, size: 14, color: Colors.purpleAccent),
                        label: Text('Admin', style: GoogleFonts.outfit(fontSize: 12, color: Colors.purpleAccent)),
                        backgroundColor: Colors.purpleAccent.withOpacity(0.15),
                        onPressed: () {
                          _emailController.text = 'admin@elitescircle.com';
                          _passwordController.text = 'password123';
                          _handleLogin();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Email field
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: AppTheme.textLight),
            decoration: const InputDecoration(
              labelText: 'Email Address',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email address' : null,
          ),
          const SizedBox(height: 16),

          // ── Password field
          TextFormField(
            controller: _passwordController,
            obscureText: !_showPassword,
            style: const TextStyle(color: AppTheme.textLight),
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                onPressed: () => setState(() => _showPassword = !_showPassword),
              ),
            ),
            onFieldSubmitted: (_) => _handleLogin(),
            validator: (v) => (v == null || v.length < 6) ? 'Password must be at least 6 characters' : null,
          ),

          // ── Forgot password
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _handleForgotPassword,
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              child: Text('Forgot password?', style: GoogleFonts.inter(color: AppTheme.primaryGold, fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 8),

          // ── Sign In button
          _buildSignInButton(),
          const SizedBox(height: 20),

          // ── Sign Up link
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text("Don't have an account? ", style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 14)),
            GestureDetector(
              onTap: () => context.go('/signup'),
              child: Text('Create one', style: GoogleFonts.outfit(color: AppTheme.primaryGold, fontWeight: FontWeight.bold, fontSize: 14)),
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
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: AppTheme.surfaceNavy,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.glassBorderBright, width: 1),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (_isGoogleLoading)
              const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryGold))
            else
              _GoogleIcon(),
            const SizedBox(width: 12),
            Text('Continue with Google', style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
          ]),
        ),
      ),
    );
  }

  Widget _buildSignInButton() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 54,
      decoration: BoxDecoration(
        gradient: AppTheme.goldGradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: _isLoading ? [] : AppTheme.goldGlow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isLoading ? null : _handleLogin,
          borderRadius: BorderRadius.circular(14),
          child: Center(
            child: _isLoading
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2.5))
                : Text('Sign In', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black)),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Column(children: [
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
          Expanded(child: Text(message, style: GoogleFonts.inter(color: AppTheme.textLight, fontSize: 13, height: 1.4))),
        ]),
      ),
    ]);
  }

  Widget _buildSuccessBanner(String message) {
    return Column(children: [
      Container(
        padding: const EdgeInsets.all(14),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppTheme.successGreen.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.successGreen.withOpacity(0.5)),
        ),
        child: Row(children: [
          const Icon(Icons.check_circle_outline, color: AppTheme.successGreen, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: GoogleFonts.inter(color: AppTheme.textLight, fontSize: 13, height: 1.4))),
        ]),
      ),
    ]);
  }
}

// Custom Google "G" icon
class _GoogleIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: CustomPaint(painter: _GoogleGPainter()),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.38;
    final paint = Paint()..style = PaintingStyle.fill;

    // Simple coloured quadrants approximating the Google G
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r), -1.57, 3.14, true, paint);
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r), 1.57, 1.57, true, paint);
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r), 3.14, 0.79, true, paint);
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r), 3.93, 0.79, true, paint);

    // White centre circle
    paint.color = Colors.white;
    canvas.drawCircle(Offset(cx, cy), r * 0.58, paint);

    // Blue right block (the horizontal bar of the G)
    paint.color = const Color(0xFF4285F4);
    canvas.drawRect(Rect.fromLTWH(cx, cy - r * 0.28, r * 0.85, r * 0.56), paint);
  }

  @override
  bool shouldRepaint(_GoogleGPainter old) => false;
}
