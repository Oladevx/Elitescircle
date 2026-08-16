import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/landing/repositories/contact_repository.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';

/// Contact screen for ElitesCircle.
class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  void _submitForm() async {
    if (_nameCtrl.text.isEmpty || _emailCtrl.text.isEmpty) {
      ECSnackbar.show(context, message: 'Please fill in your name and email', type: ECSnackbarType.error);
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      await ContactRepository().submitInquiry(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        message: _msgCtrl.text.trim(),
      );
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _nameCtrl.clear(); _emailCtrl.clear(); _msgCtrl.clear();
      ECSnackbar.show(context, message: 'Inquiry received. We will get back to you within 2 business days.', type: ECSnackbarType.success);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ECSnackbar.show(context, message: e.toString().replaceFirst('Exception: ', ''), type: ECSnackbarType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;

    return Scaffold(
      appBar: AppBar(
        title: Text('Contact Support', style: GoogleFonts.fraunces(fontWeight: FontWeight.w700, fontSize: 16)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.headset_mic_rounded, color: primary, size: 24),
                      const SizedBox(width: 10),
                      Text('Contact & Support', style: GoogleFonts.fraunces(fontSize: 18, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Questions about mentorship, mentor verification, or the platform — we typically reply within 1-2 business days.', style: GoogleFonts.manrope(fontSize: 12, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                  const SizedBox(height: 20),

                  ECTextField(controller: _nameCtrl, label: 'Full Name', hint: 'Your name'),
                  const SizedBox(height: 14),
                  ECTextField(controller: _emailCtrl, label: 'Email Address', hint: 'you@email.com'),
                  const SizedBox(height: 14),
                  ECTextField(controller: _msgCtrl, label: 'How Can We Help?', hint: 'Share your question about mentorship, programs, or the platform...', maxLines: 4),
                  const SizedBox(height: 20),

                  ECButton(
                    label: 'Submit Inquiry',
                    isLoading: _isSubmitting,
                    onPressed: _submitForm,
                    fullWidth: true,
                    size: ECButtonSize.large,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
