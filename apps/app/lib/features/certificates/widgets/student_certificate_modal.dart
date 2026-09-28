import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:elites_circle_app/core/config/app_config.dart';
import 'package:elites_circle_app/core/utils/safe_parse.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:url_launcher/url_launcher.dart';

/// Student Certificate Modal (Loop 23)
/// Displays earned certificate with official badge, verify code, shareable link, and PDF download button.
class StudentCertificateModal extends StatefulWidget {
  const StudentCertificateModal({
    required this.verifyCode,
    required this.programTitle,
    required this.mentorName,
    required this.studentName,
    required this.issuedAt,
    required this.pdfUrl,
    super.key,
  });

  final String verifyCode;
  final String programTitle;
  final String mentorName;
  final String studentName;
  final String issuedAt;
  final String pdfUrl;

  @override
  State<StudentCertificateModal> createState() => _StudentCertificateModalState();
}

class _StudentCertificateModalState extends State<StudentCertificateModal> {
  Future<void> _copyLink(String verifyUrl) async {
    try {
      await Clipboard.setData(ClipboardData(text: verifyUrl));
      if (mounted) {
        ECSnackbar.show(context,
            message: 'Verification link copied!', type: ECSnackbarType.success);
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context,
            message: 'Copy failed: $e', type: ECSnackbarType.error);
      }
    }
  }

  Future<void> _downloadPdf() async {
    final uri = tryParseUri(widget.pdfUrl);
    if (uri == null) {
      if (mounted) {
        ECSnackbar.show(context,
            message: 'Invalid certificate PDF link.',
            type: ECSnackbarType.error);
      }
      return;
    }
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && mounted) {
        ECSnackbar.show(context,
            message: 'Could not open PDF download.',
            type: ECSnackbarType.error);
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context,
            message: 'Download failed: $e', type: ECSnackbarType.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final verifyUrl = '${AppConfig.verifyBaseUrl}/${widget.verifyCode}';

    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.workspace_premium_rounded, color: Colors.amber, size: 48),
          ),
          const SizedBox(height: 16),
          Text(
            'CERTIFICATE OF COMPLETION',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: Colors.amber[800],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.programTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Awarded to ${widget.studentName} • Instructor: ${widget.mentorName}',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('VERIFICATION CODE:', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                  SelectableText(
                    widget.verifyCode,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1),
                  ),
                ],
              ),
              OutlinedButton.icon(
                onPressed: () => _copyLink(verifyUrl),
                icon: const Icon(Icons.copy_rounded, size: 16),
                label: const Text('Copy Link'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _downloadPdf,
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: const Text('Download PDF Certificate'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber[800],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
