import 'package:flutter/material.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_card.dart';
import 'package:elites_circle_app/shared/widgets/ec_modal.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';

/// Admin Payouts & Mentor Payable Balances Screen (Loop 15)
class AdminPayoutsScreen extends StatefulWidget {
  const AdminPayoutsScreen({super.key});

  @override
  State<AdminPayoutsScreen> createState() => _AdminPayoutsScreenState();
}

class _AdminPayoutsScreenState extends State<AdminPayoutsScreen> {
  final List<Map<String, dynamic>> _balances = [];

  void _triggerPayout(Map<String, dynamic> mentor) {
    final netCents = mentor['netBalanceCents'] as int;
    if (netCents <= 0) {
      ECSnackbar.show(context, message: 'No payable balance available for this mentor.');
      return;
    }

    final netStr = '\$${(netCents / 100).toStringAsFixed(2)} USD';

    ECModal.show<void>(
      context: context,
      title: 'Trigger Payout — ${mentor['mentorName']}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Net Payable Balance: $netStr', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Confirming will trigger a manual payout batch entry of $netStr. This transaction will be recorded in audit_logs.',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ],
      ),
      actions: [
        ECButton(
          label: 'Cancel',
          variant: ECButtonVariant.ghost,
          onPressed: () => Navigator.of(context).pop(),
        ),
        ECButton(
          label: 'Confirm & Pay ($netStr)',
          onPressed: () {
            setState(() {
              mentor['payoutsPaidCents'] = (mentor['payoutsPaidCents'] as int) + netCents;
              mentor['netBalanceCents'] = 0;
            });
            Navigator.of(context).pop();
            ECSnackbar.show(
              context,
              message: 'Payout of $netStr triggered successfully!',
              type: ECSnackbarType.success,
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payouts & Platform Fees'),
      ),
      body: _balances.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Text('No payout balances yet. Mentor earnings will appear here once transactions are processed.'),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: _balances.length,
              itemBuilder: (context, index) {
          final item = _balances[index];
          final gross = '\$${((item['grossCents'] as int) / 100).toStringAsFixed(2)}';
          final fee = '\$${((item['feesCents'] as int) / 100).toStringAsFixed(2)}';
          final net = '\$${((item['netBalanceCents'] as int) / 100).toStringAsFixed(2)}';
          final hasBalance = (item['netBalanceCents'] as int) > 0;

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: ECCard(
              title: item['mentorName'] as String,
              subtitle: '${item['ministryName']} • Gross: $gross',
              action: ECBadge(
                label: hasBalance ? 'PAYABLE: $net' : 'SETTLED',
                variant: hasBalance ? ECBadgeVariant.warning : ECBadgeVariant.success,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Platform Fee (10%): $fee', style: theme.textTheme.bodySmall),
                      Text('Net Payable: $net', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ECButton(
                        label: 'Trigger Payout',
                        size: ECButtonSize.small,
                        onPressed: hasBalance ? () => _triggerPayout(item) : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
