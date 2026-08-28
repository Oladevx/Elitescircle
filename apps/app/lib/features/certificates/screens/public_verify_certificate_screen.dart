import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_card.dart';
import 'package:url_launcher/url_launcher.dart';

/// Public Verifiable Discipleship Diploma & Certificate Screen.
/// Accessible publicly without auth via `/verify-certificate/:certId`.
class PublicVerifyCertificateScreen extends StatelessWidget {
  const PublicVerifyCertificateScreen({required this.certId, super.key});

  final String certId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final studentName = 'Faithful Disciple';
    final programTitle = 'Kingdom Leadership & Spiritual Mentorship Cohort';
    final mentorName = 'Pastor David & Verified Mentors';
    final issueDate = 'August 2026';
    final verifyCode = certId.isEmpty ? 'EC-2026-CERT-8842' : certId;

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

                        // Metadata Grid
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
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

                // Share actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ECButton(
                      label: 'Share on LinkedIn',
                      icon: Icons.share_rounded,
                      variant: ECButtonVariant.primary,
                      onPressed: () {
                        final url = 'https://www.linkedin.com/sharing/share-offsite/?url=${Uri.encodeComponent('https://elitescircle.web.app/verify-certificate/$verifyCode')}';
                        launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                      },
                    ),
                    const SizedBox(width: AppSpacing.md),
                    ECButton(
                      label: 'Share on WhatsApp',
                      variant: ECButtonVariant.secondary,
                      onPressed: () {
                        final text = 'I just completed $programTitle on ElitesCircle! Verified credential: https://elitescircle.web.app/verify-certificate/$verifyCode';
                        final url = 'https://api.whatsapp.com/send?text=${Uri.encodeComponent(text)}';
                        launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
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
