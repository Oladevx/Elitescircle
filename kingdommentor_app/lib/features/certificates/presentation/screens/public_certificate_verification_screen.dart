import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/certificates/providers/certificate_provider.dart';

class PublicCertificateVerificationScreen extends ConsumerWidget {
  final String verificationCode;

  const PublicCertificateVerificationScreen({super.key, required this.verificationCode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final certAsync = ref.watch(publicCertificateVerifierProvider(verificationCode));

    return Scaffold(
      appBar: AppBar(title: const Text('Credential Verification')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            child: certAsync.when(
              data: (data) {
                final isValid = data['isValid'] as bool? ?? false;

                return Card(
                  elevation: 8,
                  child: Padding(
                    padding: const EdgeInsets.all(36),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isValid ? Icons.verified : Icons.gpp_bad,
                          size: 72,
                          color: isValid ? AppTheme.successGreen : AppTheme.errorRed,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isValid ? 'AUTHENTIC KINGDOM CREDENTIAL' : 'INVALID OR REVOKED CREDENTIAL',
                          style: GoogleFonts.outfit(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: isValid ? AppTheme.successGreen : AppTheme.errorRed,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('Verification Code: ${data["verificationCode"]}', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppTheme.primaryGold)),
                        const Divider(height: 32, color: Colors.white10),
                        _buildDetailRow('Recipient Student', data['studentName']),
                        _buildDetailRow('Mentorship Program', data['programTitle']),
                        _buildDetailRow('Issuing Mentor', '${data["mentorName"]} (${data["mentorTitle"]})'),
                        _buildDetailRow('Date of Issuance', data['issuedAt']?.toString().split('T')[0] ?? ''),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: AppTheme.surfaceNavy, borderRadius: BorderRadius.circular(8)),
                          child: const Row(
                            children: [
                              Icon(Icons.security, color: AppTheme.primaryGold, size: 20),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'This record is cryptographically verified against the KingdomMentor Postgres ledger.',
                                  style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: AppTheme.errorRed),
                      const SizedBox(height: 16),
                      Text('Verification Failed', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.errorRed)),
                      const SizedBox(height: 8),
                      Text('No matching certificate found for code: $verificationCode'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 14)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textLight),
            ),
          ),
        ],
      ),
    );
  }
}
