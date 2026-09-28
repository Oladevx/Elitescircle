import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/config/app_config.dart';
import 'package:elites_circle_app/core/network/dio_client.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/core/utils/safe_parse.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_card.dart';
import 'package:url_launcher/url_launcher.dart';

/// Public Verifiable Diploma & Certificate Screen.
/// Verifies [certId] against the backend; shows NOT FOUND on invalid.
class PublicVerifyCertificateScreen extends StatefulWidget {
  const PublicVerifyCertificateScreen({required this.certId, super.key});

  final String certId;

  @override
  State<PublicVerifyCertificateScreen> createState() =>
      _PublicVerifyCertificateScreenState();
}

class _PublicVerifyCertificateScreenState
    extends State<PublicVerifyCertificateScreen> {
  bool _isLoading = true;
  String? _error;
  Map<String, dynamic>? _cert;

  @override
  void initState() {
    super.initState();
    _verify();
  }

  Future<void> _verify() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      // Prefer backend verify API (applies signature/anti-forgery checks).
      try {
        final res = await createDio().get<Map<String, dynamic>>(
          '${AppConfig.apiBaseUrl}/certificates/verify/${Uri.encodeComponent(widget.certId)}',
        );
        final data = res.data;
        if (data != null && (data['valid'] == true || data['certificate'] != null)) {
          if (!mounted) return;
          setState(() {
            _cert = (data['certificate'] as Map<String, dynamic>?) ?? data;
            _isLoading = false;
          });
          return;
        }
        throw Exception('NOT FOUND');
      } on DioException catch (e) {
        if (e.response?.statusCode == 404) throw Exception('NOT FOUND');
        // Fall through to Supabase lookup when backend is unreachable.
      }
      final rows = await Supabase.instance.client
          .from('certificates')
          .select('*')
          .or('verify_code.eq.${widget.certId},id.eq.${widget.certId}')
          .limit(1);
      final list = rows as List;
      if (list.isEmpty) throw Exception('NOT FOUND');
      if (!mounted) return;
      setState(() {
        _cert = list.first as Map<String, dynamic>;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'NOT FOUND';
        _isLoading = false;
      });
    }
  }

  Future<void> _launch(Uri? uri) async {
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null || _cert == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('ElitesCircle Verification')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cancel_outlined, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text('NOT FOUND',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
              const SizedBox(height: 8),
              Text('No verified credential matches "${widget.certId}".',
                  style: theme.textTheme.bodyMedium),
              const SizedBox(height: 16),
              ECButton(label: 'Retry', onPressed: _verify),
            ],
          ),
        ),
      );
    }

    final c = _cert!;
    final studentName =
        (c['student_name'] ?? c['studentName'] ?? 'Faithful Disciple') as String;
    final programTitle = (c['program_title'] ??
        c['programTitle'] ??
        'Kingdom Leadership & Spiritual Mentorship Cohort') as String;
    final mentorName =
        (c['mentor_name'] ?? c['mentorName'] ?? 'Verified Mentors') as String;
    final issueDate =
        (c['issued_at'] ?? c['issueDate'] ?? c['created_at'] ?? '') as String;
    final verifyCode =
        (c['verify_code'] ?? c['verifyCode'] ?? widget.certId) as String;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Image.asset('assets/images/logo.png', width: 26, height: 26, fit: BoxFit.cover),
            ),
            const SizedBox(width: 8),
            Text(
              'ElitesCircle Verification',
              style: GoogleFonts.fraunces(fontWeight: FontWeight.w700, fontSize: 16),
            ),
          ],
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Verification Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified_rounded, color: Color(0xFF10B981), size: 18),
                      SizedBox(width: 6),
                      Text(
                        'OFFICIALLY VERIFIED CREDENTIAL',
                        style: TextStyle(
                          color: Color(0xFF10B981),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Diploma Certificate Card
                ECCard(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      children: [
                        const Icon(Icons.workspace_premium_rounded, size: 56, color: Color(0xFFF59E0B)),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'CERTIFICATE OF COMPLETION',
                          style: GoogleFonts.fraunces(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5,
                            color: const Color(0xFFB45309),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'ELITESCIRCLE KINGDOM ACADEMY',
                          style: GoogleFonts.manrope(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.0,
                            color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        const Divider(),
                        const SizedBox(height: AppSpacing.lg),
                        Text('This is to certify that', style: theme.textTheme.bodyMedium),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          studentName,
                          style: GoogleFonts.fraunces(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'has successfully completed all coursework, live mastermind sessions, and biblical discipleship requirements for:',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          programTitle,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.manrope(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        const Divider(),
                        const SizedBox(height: AppSpacing.md),

                        // Metadata — Wrap to prevent 320px overflow
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('MENTOR', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey[500])),
                                const SizedBox(height: 2),
                                Text(mentorName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('DATE ISSUED', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey[500])),
                                const SizedBox(height: 2),
                                Text(issueDate, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('VERIFY ID', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey[500])),
                                const SizedBox(height: 2),
                                Text(verifyCode, style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.bold, fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Share actions — Wrap to prevent 320px overflow
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    ECButton(
                      label: 'Share on LinkedIn',
                      icon: Icons.share_rounded,
                      variant: ECButtonVariant.primary,
                      onPressed: () {
                        final url = 'https://www.linkedin.com/sharing/share-offsite/?url=${Uri.encodeComponent('${AppConfig.verifyBaseUrl}/$verifyCode')}';
                        _launch(tryParseUri(url));
                      },
                    ),
                    ECButton(
                      label: 'Share on WhatsApp',
                      variant: ECButtonVariant.secondary,
                      onPressed: () {
                        final text = 'I just completed $programTitle on ElitesCircle! Verified credential: ${AppConfig.verifyBaseUrl}/$verifyCode';
                        final url = 'https://api.whatsapp.com/send?text=${Uri.encodeComponent(text)}';
                        _launch(tryParseUri(url));
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
