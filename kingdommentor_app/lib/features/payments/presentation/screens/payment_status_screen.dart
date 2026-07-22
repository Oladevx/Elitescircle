import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/payments/providers/payment_provider.dart';
import 'package:kingdommentor_app/features/programs/providers/program_provider.dart';
import 'package:go_router/go_router.dart';

class PaymentStatusScreen extends ConsumerStatefulWidget {
  final String providerTxId;

  const PaymentStatusScreen({super.key, required this.providerTxId});

  @override
  ConsumerState<PaymentStatusScreen> createState() => _PaymentStatusScreenState();
}

class _PaymentStatusScreenState extends ConsumerState<PaymentStatusScreen> {
  bool _isConfirmed = false;
  bool _isFailed = false;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _startPolling();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  void _startPolling() {
    _pollingTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      try {
        final repo = ref.read(paymentRepositoryProvider);
        final statusRes = await repo.verifyPayment(widget.providerTxId);

        if (statusRes['enrolled'] == true || statusRes['status'] == 'succeeded') {
          timer.cancel();
          setState(() => _isConfirmed = true);
          ref.refresh(studentEnrolledProgramsProvider);
        } else if (statusRes['status'] == 'failed') {
          timer.cancel();
          setState(() => _isFailed = true);
        }
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(36),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!_isConfirmed && !_isFailed) ...[
                      const SizedBox(
                        height: 56,
                        width: 56,
                        child: CircularProgressIndicator(color: AppTheme.primaryGold, strokeWidth: 4),
                      ),
                      const SizedBox(height: 24),
                      Text('Confirming Payment...', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Verifying transaction with payment gateway. Please wait...', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textMuted)),
                    ] else if (_isConfirmed) ...[
                      const Icon(Icons.check_circle, size: 72, color: AppTheme.successGreen),
                      const SizedBox(height: 20),
                      Text('Payment Confirmed!', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.successGreen)),
                      const SizedBox(height: 8),
                      const Text('You are officially enrolled in the mentorship program.', textAlign: TextAlign.center),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () => context.go('/discovery'),
                        child: const Text('Return to My Dashboard'),
                      ),
                    ] else ...[
                      const Icon(Icons.error_outline, size: 72, color: AppTheme.errorRed),
                      const SizedBox(height: 20),
                      Text('Payment Verification Failed', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.errorRed)),
                      const SizedBox(height: 8),
                      const Text('Transaction could not be completed or was cancelled.', textAlign: TextAlign.center),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () => context.go('/discovery'),
                        child: const Text('Back to Programs'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
