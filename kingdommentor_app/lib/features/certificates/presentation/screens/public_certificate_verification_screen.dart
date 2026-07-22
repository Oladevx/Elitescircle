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
      appBar: AppBar(
        title: const Text('Credential Verification Ledger'),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 680),
              child: certAsync.when(
                data: (data) {
                  final isValid = data['isValid'] as bool? ?? false;

                  return Container(
                    decoration: BoxDecoration(
                      color: AppTheme.cardNavy,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: isValid ? AppTheme.primaryGold : AppTheme.errorRed,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (isValid ? AppTheme.primaryGold : AppTheme.errorRed).withOpacity(0.25),
                          blurRadius: 30,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Top Gold Crest Seal
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: isValid ? AppTheme.goldGradient : null,
                              color: isValid ? null : AppTheme.errorRed.withOpacity(0.2),
                              shape: BoxShape.circle,
                              boxShadow: isValid
                                  ? [BoxShadow(color: AppTheme.primaryGold.withOpacity(0.4), blurRadius: 20)]
                                  : null,
                            ),
                            child: Icon(
                              isValid ? Icons.workspace_premium : Icons.gpp_bad,
                              size: 56,
                              color: isValid ? Colors.black : AppTheme.errorRed,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            isValid ? 'AUTHENTIC KINGDOM CREDENTIAL' : 'INVALID OR REVOKED CREDENTIAL',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.outfit(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: isValid ? AppTheme.primaryGold : AppTheme.errorRed,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceNavy,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppTheme.glassBorder),
                            ),
                            child: Text(
                              'Code: ${data["verificationCode"]}',
                              style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppTheme.textLight, fontSize: 13),
                            ),
                          ),
                          const Divider(height: 36, color: AppTheme.glassBorder),
                          _buildDetailRow('Recipient Disciple', data['studentName'] ?? 'N/A'),
                          _buildDetailRow('Kingdom Program', data['programTitle'] ?? 'N/A'),
                          _buildDetailRow('Issuing Mentor', '${data["mentorName"]} (${data["mentorTitle"]})'),
                          _buildDetailRow('Date of Issuance', data['issuedAt']?.toString().split('T')[0] ?? 'N/A'),
                          const SizedBox(height: 28),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceNavy,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.glassBorder),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.verified_user, color: AppTheme.primaryGold, size: 24),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    'This verifiable credential is cryptographically backed by the KingdomMentor Postgres Ledger.',
                                    style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted, height: 1.4),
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
                loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primaryGold)),
                error: (err, _) => Container(
                  padding: const EdgeInsets.all(36),
                  decoration: BoxDecoration(
                    color: AppTheme.cardNavy,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppTheme.errorRed),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: AppTheme.errorRed),
                      const SizedBox(height: 16),
                      Text('Verification Failed', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.errorRed)),
                      const SizedBox(height: 8),
                      Text('No matching certificate found for code: $verificationCode', style: const TextStyle(color: AppTheme.textMuted)),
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
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 14)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textLight),
            ),
          ),
        ],
      ),
    );
  }
}
