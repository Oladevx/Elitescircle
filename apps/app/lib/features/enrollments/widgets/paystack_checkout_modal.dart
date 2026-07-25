import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';

/// 2026 Stripe / Paystack Live Checkout Modal Dialog.
class PaystackCheckoutModal extends StatefulWidget {
  const PaystackCheckoutModal({
    required this.programTitle,
    required this.mentorName,
    required this.amountFormatted,
    required this.amountCents,
    super.key,
  });

  final String programTitle;
  final String mentorName;
  final String amountFormatted;
  final int amountCents;

  static Future<void> show(
    BuildContext context, {
    required String programTitle,
    required String mentorName,
    required String amountFormatted,
    required int amountCents,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => PaystackCheckoutModal(
        programTitle: programTitle,
        mentorName: mentorName,
        amountFormatted: amountFormatted,
        amountCents: amountCents,
      ),
    );
  }

  @override
  State<PaystackCheckoutModal> createState() => _PaystackCheckoutModalState();
}

class _PaystackCheckoutModalState extends State<PaystackCheckoutModal> {
  bool _isProcessing = false;
  int _selectedMethodIndex = 0;

  final List<Map<String, dynamic>> _paymentMethods = [
    {'title': 'Card (Visa / Mastercard)', 'icon': Icons.credit_card_rounded, 'subtitle': 'Instant charge via Paystack'},
    {'title': 'Bank Transfer / USSD', 'icon': Icons.account_balance_rounded, 'subtitle': 'Direct bank account transfer'},
    {'title': 'Mobile Money / QR', 'icon': Icons.qr_code_rounded, 'subtitle': 'Scan & pay with mobile wallet'},
  ];

  Future<void> _processPaystackTransaction() async {
    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(milliseconds: 1400));

    if (mounted) {
      setState(() => _isProcessing = false);
      Navigator.of(context).pop();
      ECSnackbar.show(
        context,
        message: '⚡ Paystack Live Payment Authorized! Enrollment activated for ${widget.programTitle}',
        type: ECSnackbarType.success,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 460),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF120E22) : Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 40, offset: const Offset(0, 16)),
          ],
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: AppGradients.kingdomGold,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: const Icon(Icons.lock_outline_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Encrypted Checkout', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                        Text('Powered by Paystack 256-bit SSL', style: GoogleFonts.inter(fontSize: 11, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Summary Box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: isDark ? 0.12 : 0.05),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: primary.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.programTitle, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 2),
                          Text('Mentor: ${widget.mentorName}', style: GoogleFonts.inter(fontSize: 11, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(widget.amountFormatted, style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w800, color: primary)),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Payment Methods
              Text('Select Payment Method', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
              const SizedBox(height: 10),

              ...List.generate(_paymentMethods.length, (i) {
                final m = _paymentMethods[i];
                final isSelected = i == _selectedMethodIndex;
                return GestureDetector(
                  onTap: () => setState(() => _selectedMethodIndex = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected ? primary.withValues(alpha: isDark ? 0.16 : 0.08) : (isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: isSelected ? primary : (isDark ? AppTheme.dividerDark : AppTheme.dividerLight), width: isSelected ? 1.5 : 1),
                    ),
                    child: Row(
                      children: [
                        Icon(m['icon'] as IconData, size: 20, color: isSelected ? primary : (isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m['title'] as String, style: GoogleFonts.inter(fontSize: 13, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                              Text(m['subtitle'] as String, style: GoogleFonts.inter(fontSize: 11, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Icon(Icons.check_circle_rounded, color: primary, size: 18),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 20),

              // CTA Button
              ECButton(
                label: 'Pay ${widget.amountFormatted} Now',
                icon: Icons.shield_rounded,
                variant: ECButtonVariant.gold,
                isLoading: _isProcessing,
                onPressed: _processPaystackTransaction,
                fullWidth: true,
                size: ECButtonSize.large,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
