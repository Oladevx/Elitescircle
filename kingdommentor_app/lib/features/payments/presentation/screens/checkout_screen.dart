import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/payments/providers/payment_provider.dart';
import 'package:go_router/go_router.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  final String programId;
  final double price;
  final String title;

  const CheckoutScreen({
    super.key,
    required this.programId,
    required this.price,
    required this.title,
  });

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  String _selectedProvider = 'stripe';
  bool _isProcessing = false;

  Future<void> _handleCheckout() async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      context.go('/login');
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final repo = ref.read(paymentRepositoryProvider);
      final res = await repo.initializePayment(
        userId: user.id,
        programId: widget.programId,
        provider: _selectedProvider,
      );

      final providerTxId = res['providerTxId'] as String;

      if (mounted) {
        context.go('/payment/status/$providerTxId');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Payment initialization failed: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(title: const Text('Secure Checkout')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: BoxConstraints(maxWidth: isDesktop ? 600 : 440),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Order Summary', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primaryGold)),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold))),
                        Text('\$${widget.price.toStringAsFixed(2)}', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const Divider(height: 32, color: Colors.white10),
                    Text('Select Payment Method', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    RadioListTile<String>(
                      value: 'stripe',
                      groupValue: _selectedProvider,
                      activeColor: AppTheme.primaryGold,
                      title: const Text('Credit / Debit Card (Stripe Global)'),
                      subtitle: const Text('Visa, Mastercard, American Express, Apple Pay'),
                      onChanged: (val) => setState(() => _selectedProvider = val!),
                    ),
                    RadioListTile<String>(
                      value: 'paystack',
                      groupValue: _selectedProvider,
                      activeColor: AppTheme.primaryGold,
                      title: const Text('Paystack (African Local Gateway)'),
                      subtitle: const Text('Naira, Cedi, Shilling, Bank Transfer'),
                      onChanged: (val) => setState(() => _selectedProvider = val!),
                    ),
                    RadioListTile<String>(
                      value: 'flutterwave',
                      groupValue: _selectedProvider,
                      activeColor: AppTheme.primaryGold,
                      title: const Text('Flutterwave (Mobile Money & Cards)'),
                      subtitle: const Text('MPesa, MTN MoMo, Airtel Money'),
                      onChanged: (val) => setState(() => _selectedProvider = val!),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _isProcessing ? null : _handleCheckout,
                      child: _isProcessing
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                            )
                          : Text('Proceed to Pay \$${widget.price.toStringAsFixed(2)}'),
                    ),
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
