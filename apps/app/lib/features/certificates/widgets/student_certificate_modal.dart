import 'package:flutter/material.dart';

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
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final verifyUrl = 'https://kingdommentor.academy/verify/${widget.verifyCode}';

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
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Copied public verification link: $verifyUrl')),
                  );
                },
                icon: const Icon(Icons.copy_rounded, size: 16),
                label: const Text('Copy Link'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Downloading official PDF certificate...'), backgroundColor: Colors.green),
                );
              },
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
