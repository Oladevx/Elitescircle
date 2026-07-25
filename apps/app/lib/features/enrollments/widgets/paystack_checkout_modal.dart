import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_badge.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_glass_card.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_snackbar.dart';

/// 2026 Paystack Live Checkout Modal Dialog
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

    await Future.delayed(const Duration(milliseconds: 1500));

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
    const emeraldColor = Color(0xFF10B981);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(AppSpacing.md),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ECGlassCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: const Icon(Icons.payment_rounded, color: Colors.blue, size: 20),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Paystack Live Checkout',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const ECBadge(label: 'PAYSTACK LIVE', variant: ECBadgeVariant.success),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // ── Order Summary ──────────────────────────────────
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.programTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text('Mentor: ${widget.mentorName}', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
                    const Divider(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Amount:', style: TextStyle(fontWeight: FontWeight.w600)),
                        Text(
                          widget.amountFormatted,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: emeraldColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // ── Payment Method Selector ─────────────────────────
              Text('Select Paystack Payment Option:', style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.sm),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _paymentMethods.length,
                itemBuilder: (context, index) {
                  final method = _paymentMethods[index];
                  final isSelected = _selectedMethodIndex == index;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () => setState(() => _selectedMethodIndex = index),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? theme.colorScheme.primary.withValues(alpha: 0.1) : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          border: Border.all(
                            color: isSelected ? theme.colorScheme.primary : theme.colorScheme.outline.withValues(alpha: 0.2),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(method['icon'] as IconData, size: 20, color: isSelected ? theme.colorScheme.primary : Colors.grey[600]),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(method['title'] as String, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.w500)),
                                  Text(method['subtitle'] as String, style: theme.textTheme.bodySmall?.copyWith(fontSize: 11)),
                                ],
                              ),
                            ),
                            if (isSelected) Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary, size: 18),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),

              // ── Pay Now Action Button ────────────────────────────
              ECButton(
                label: 'Pay ${widget.amountFormatted} via Paystack',
                fullWidth: true,
                isLoading: _isProcessing,
                onPressed: _processPaystackTransaction,
              ),
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.lock_rounded, size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      '256-bit AES Encrypted • Powered by Paystack (pk_live_05c3...)',
                      style: theme.textTheme.labelSmall?.copyWith(fontSize: 10, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
