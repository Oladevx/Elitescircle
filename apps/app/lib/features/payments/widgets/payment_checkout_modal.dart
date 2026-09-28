import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/payments/repositories/payment_repository.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';

import 'package:elites_circle_app/core/utils/safe_parse.dart';
/// Real checkout sheet: creates a payment intent via the API, then opens the
/// provider's hosted checkout page (Paystack / Flutterwave / Stripe resolved
/// server-side by the mentor's region). The app never marks a payment as
/// successful — enrollment is activated by the verified provider webhook.
class PaymentCheckoutModal extends StatefulWidget {
  const PaymentCheckoutModal({
    required this.programId,
    required this.programTitle,
    required this.priceCents,
    required this.currency,
    required this.mentorName,
    super.key,
  });

  final String programId;
  final String programTitle;
  final int priceCents;
  final String currency;
  final String mentorName;

  static Future<void> show(
    BuildContext context, {
    required String programId,
    required String programTitle,
    required int priceCents,
    required String currency,
    required String mentorName,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: PaymentCheckoutModal(
          programId: programId,
          programTitle: programTitle,
          priceCents: priceCents,
          currency: currency,
          mentorName: mentorName,
        ),
      ),
    );
  }

  @override
  State<PaymentCheckoutModal> createState() => _PaymentCheckoutModalState();
}

class _PaymentCheckoutModalState extends State<PaymentCheckoutModal> {
  final PaymentRepository _repository = PaymentRepository();

  bool _isCreatingIntent = false;
  PaymentIntentResult? _intent;
  String? _error;

  String get _priceStr {
    final format = NumberFormat.simpleCurrency(name: widget.currency);
    return format.format(widget.priceCents / 100);
  }

  Future<void> _startCheckout() async {
    setState(() {
      _isCreatingIntent = true;
      _error = null;
    });

    try {
      final intent = await _repository.createProgramIntent(
        programId: widget.programId,
      );

      final url = intent.checkoutUrl;
      if (url == null || url.isEmpty) {
        throw Exception(
          'The payment provider is not configured for this program yet. '
          'Please try again later.',
        );
      }

      final launched = await (() async {
        final uri = tryParseUri(url);
        if (uri == null) throw Exception('Invalid checkout link.');
        return launchUrl(uri, mode: LaunchMode.externalApplication);
      })();
      if (!launched) {
        throw Exception('Could not open the checkout page. Please try again.');
      }

      if (!mounted) return;
      setState(() {
        _intent = intent;
        _isCreatingIntent = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isCreatingIntent = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _reopenCheckout() async {
    final url = _intent?.checkoutUrl;
    if (url == null) return;
    final uri = tryParseUri(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: SingleChildScrollView(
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
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(widget.programTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Mentor: ${widget.mentorName}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Price:', style: theme.textTheme.bodyMedium),
                Text(
                  _priceStr,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(),
            const SizedBox(height: AppSpacing.md),
            if (_intent != null) ...[
              Icon(
                Icons.open_in_new_rounded,
                color: theme.colorScheme.primary,
                size: 32,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Checkout opened in your browser',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Complete your payment with ${_intent!.provider.toUpperCase()} '
                'in the page we just opened. Your enrollment is activated '
                'automatically once the payment is confirmed — usually within '
                'a minute.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              ECButton(
                label: 'Open checkout page again',
                variant: ECButtonVariant.secondary,
                onPressed: _reopenCheckout,
              ),
              const SizedBox(height: AppSpacing.sm),
              ECButton(
                label: 'Done',
                onPressed: () {
                  ECSnackbar.show(
                    context,
                    message:
                        'If you completed the payment, your enrollment will appear in My Programs shortly.',
                    type: ECSnackbarType.info,
                  );
                  Navigator.of(context).pop();
                },
              ),
            ] else ...[
              Text(
                'You will be redirected to a secure hosted checkout page. The '
                'payment provider is selected automatically based on the '
                'mentor\'s region and your currency.',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _error!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              ECButton(
                label: _isCreatingIntent
                    ? 'Starting checkout...'
                    : 'Proceed to Secure Checkout ($_priceStr)',
                isLoading: _isCreatingIntent,
                onPressed: _isCreatingIntent ? null : _startCheckout,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
