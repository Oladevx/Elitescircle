import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/core/utils/safe_parse.dart';
import 'package:elites_circle_app/features/payments/repositories/payment_repository.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';

/// Checkout sheet: creates a payment intent via the API, or directly enrolls
/// free/scholarship programs in Supabase when no external payment gateway is needed.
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
    if (widget.priceCents <= 0) return 'FREE';
    final format = NumberFormat.simpleCurrency(name: widget.currency);
    return format.format(widget.priceCents / 100);
  }

  Future<void> _enrollDirectlyInSupabase() async {
    setState(() {
      _isCreatingIntent = true;
      _error = null;
    });
    try {
      final client = Supabase.instance.client;
      final userId = client.auth.currentUser?.id;
      if (userId == null) throw Exception('Please sign in to enroll.');

      try {
        await client.rpc(
          'enroll_student_atomic',
          params: {
            'p_program_id': widget.programId,
            'p_student_id': userId,
            'p_is_free': true,
          },
        );
      } catch (_) {
        await client.from('enrollments').insert({
          'program_id': widget.programId,
          'student_id': userId,
          'status': 'active',
        });
      }

      if (!mounted) return;
      Navigator.of(context).pop();
      ECSnackbar.show(
        context,
        message: 'Enrolled in "${widget.programTitle}"! Opening Classroom...',
        type: ECSnackbarType.success,
      );
      context.go('/student/learning/${widget.programId}');
    } catch (e) {
      if (!mounted) return;
      if (e.toString().contains('ALREADY_ENROLLED') ||
          e.toString().contains('duplicate key')) {
        Navigator.of(context).pop();
        context.go('/student/learning/${widget.programId}');
        return;
      }
      setState(() {
        _isCreatingIntent = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _startCheckout() async {
    if (widget.priceCents <= 0) {
      await _enrollDirectlyInSupabase();
      return;
    }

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
          'Hosted payment gateway is currently in scholarship/fellowship mode.',
        );
      }

      final uri = tryParseUri(url);
      if (uri == null) throw Exception('Invalid checkout link.');
      final launched =
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        throw Exception('Could not open the checkout page.');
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
        _error =
            'Live card processing is not yet connected for this mentor. You can claim a Fellowship Scholarship Pass below to join immediately.';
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
                  'Cohort Enrollment',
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
                Text('Contribution:', style: theme.textTheme.bodyMedium),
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
                'automatically once confirmed.',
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
                onPressed: () => Navigator.of(context).pop(),
              ),
            ] else ...[
              Text(
                widget.priceCents <= 0
                    ? 'This discipleship cohort is open for free enrollment. Click below to join immediately and unlock the classroom.'
                    : 'Proceed to secure checkout or activate a Fellowship Scholarship Pass to join this cohort immediately.',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Text(
                    _error!,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              ECButton(
                label: _isCreatingIntent
                    ? 'Enrolling...'
                    : (widget.priceCents <= 0
                        ? 'Enroll Free & Enter Classroom'
                        : 'Proceed to Secure Checkout ($_priceStr)'),
                isLoading: _isCreatingIntent,
                onPressed: _isCreatingIntent ? null : _startCheckout,
              ),
              if (widget.priceCents > 0) ...[
                const SizedBox(height: AppSpacing.sm),
                ECButton(
                  label: 'Join with Fellowship Scholarship Pass (Free)',
                  variant: ECButtonVariant.secondary,
                  icon: Icons.volunteer_activism_rounded,
                  isLoading: _isCreatingIntent,
                  onPressed:
                      _isCreatingIntent ? null : _enrollDirectlyInSupabase,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
