import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_snackbar.dart';

/// Payment Checkout Modal (Loop 13)
/// Provider-agnostic client checkout sheet displaying regional provider selection badge.
class PaymentCheckoutModal extends StatefulWidget {
  const PaymentCheckoutModal({
    required this.programTitle,
    required this.priceCents,
    required this.currency,
    required this.mentorCountry,
    this.onCheckoutSuccess,
    super.key,
  });

  final String programTitle;
  final int priceCents;
  final String currency;
  final String mentorCountry;
  final VoidCallback? onCheckoutSuccess;

  @override
  State<PaymentCheckoutModal> createState() => _PaymentCheckoutModalState();
}

class _PaymentCheckoutModalState extends State<PaymentCheckoutModal> {
  late String _selectedProvider;
  bool _isLoading = false;
  final TextEditingController _promoController = TextEditingController();
  int _discountCents = 0;
  String? _appliedCouponCode;

  @override
  void initState() {
    super.initState();
    final africanCurrencies = ['NGN', 'GHS', 'KES', 'ZAR'];
    if (africanCurrencies.contains(widget.currency.toUpperCase())) {
      _selectedProvider = 'paystack';
    } else {
      _selectedProvider = 'stripe';
    }
  }

  void _applyPromoCode() {
    final code = _promoController.text.trim().toUpperCase();
    if (code.isEmpty) return;

    if (code == 'KINGDOM20') {
      setState(() {
        _discountCents = (widget.priceCents * 0.20).round();
        _appliedCouponCode = code;
      });
      KMSnackbar.show(context, message: 'Coupon KINGDOM20 applied! 20% OFF', type: KMSnackbarType.success);
    } else {
      KMSnackbar.show(context, message: 'Invalid or expired promo code.');
    }
  }

  Future<void> _processCheckout() async {
    setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 1200));

    if (!mounted) return;
    setState(() => _isLoading = false);

    KMSnackbar.show(
      context,
      message: 'Checkout intent initialized with ${_selectedProvider.toUpperCase()}. Launching checkout...',
      type: KMSnackbarType.success,
    );

    Navigator.of(context).pop();
    widget.onCheckoutSuccess?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final finalPriceCents = (widget.priceCents - _discountCents).clamp(0, widget.priceCents);
    final priceStr = '\$${(finalPriceCents / 100).toStringAsFixed(2)} ${widget.currency}';
    final discountStr = '-\$${(_discountCents / 100).toStringAsFixed(2)}';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Enrollment Checkout',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            widget.programTitle,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          // Promo Code Row
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _promoController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    hintText: 'Promo / Coupon Code',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              KMButton(
                label: 'Apply',
                size: KMButtonSize.small,
                variant: KMButtonVariant.secondary,
                onPressed: _applyPromoCode,
              ),
            ],
          ),
          if (_appliedCouponCode != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Coupon Applied ($_appliedCouponCode):', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary)),
                Text(discountStr, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Price:', style: theme.textTheme.bodyMedium),
              Text(
                priceStr,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(),
          const SizedBox(height: AppSpacing.sm),
          Text('Select Payment Gateway:', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Text('Paystack'),
                  selected: _selectedProvider == 'paystack',
                  onSelected: (val) {
                    if (val) setState(() => _selectedProvider = 'paystack');
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: ChoiceChip(
                  label: const Text('Flutterwave'),
                  selected: _selectedProvider == 'flutterwave',
                  onSelected: (val) {
                    if (val) setState(() => _selectedProvider = 'flutterwave');
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: ChoiceChip(
                  label: const Text('Stripe'),
                  selected: _selectedProvider == 'stripe',
                  onSelected: (val) {
                    if (val) setState(() => _selectedProvider = 'stripe');
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.lock_outline_rounded, size: 16, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    '256-bit SSL encrypted. Secret keys isolated server-side.',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          KMButton(
            label: _isLoading ? 'Processing...' : 'Proceed to Checkout ($priceStr)',
            isLoading: _isLoading,
            onPressed: _processCheckout,
          ),
        ],
      ),
    );
  }
}
