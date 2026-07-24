import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_badge.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_card.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_modal.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_snackbar.dart';

/// Admin Payouts & Mentor Payable Balances Screen (Loop 15)
class AdminPayoutsScreen extends StatefulWidget {
  const AdminPayoutsScreen({super.key});

  @override
  State<AdminPayoutsScreen> createState() => _AdminPayoutsScreenState();
}

class _AdminPayoutsScreenState extends State<AdminPayoutsScreen> {
  final List<Map<String, dynamic>> _balances = [
    {
      'mentorId': 'm1',
      'mentorName': 'Pastor David Okon',
      'email': 'david.okon@example.com',
      'ministryName': 'Grace Discipleship Ministries',
      'grossCents': 270000, // $2,700.00
      'feesCents': 27000,   // $270.00 (10% platform fee)
      'mentorEarnedCents': 243000, // $2,430.00
      'payoutsPaidCents': 150000,  // $1,500.00
      'netBalanceCents': 93000,    // $930.00 net payable
    },
    {
      'mentorId': 'm2',
      'mentorName': 'Dr. Elizabeth Mensah',
      'email': 'elizabeth.m@example.com',
      'ministryName': 'Kingdom Leadership Academy',
      'grossCents': 180000, // $1,800.00
      'feesCents': 18000,   // $180.00
      'mentorEarnedCents': 162000, // $1,620.00
      'payoutsPaidCents': 162000,  // $1,620.00
      'netBalanceCents': 0,        // $0.00 net payable
    },
  ];

  void _triggerPayout(Map<String, dynamic> mentor) {
    final netCents = mentor['netBalanceCents'] as int;
    if (netCents <= 0) {
      KMSnackbar.show(context, message: 'No payable balance available for this mentor.');
      return;
    }

    final netStr = '\$${(netCents / 100).toStringAsFixed(2)} USD';

    KMModal.show<void>(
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
        KMButton(
          label: 'Cancel',
          variant: KMButtonVariant.ghost,
          onPressed: () => Navigator.of(context).pop(),
        ),
        KMButton(
          label: 'Confirm & Pay ($netStr)',
          onPressed: () {
            setState(() {
              mentor['payoutsPaidCents'] = (mentor['payoutsPaidCents'] as int) + netCents;
              mentor['netBalanceCents'] = 0;
            });
            Navigator.of(context).pop();
            KMSnackbar.show(
              context,
              message: 'Payout of $netStr triggered successfully!',
              type: KMSnackbarType.success,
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
      body: ListView.builder(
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
            child: KMCard(
              title: item['mentorName'] as String,
              subtitle: '${item['ministryName']} • Gross: $gross',
              action: KMBadge(
                label: hasBalance ? 'PAYABLE: $net' : 'SETTLED',
                variant: hasBalance ? KMBadgeVariant.warning : KMBadgeVariant.success,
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
                      KMButton(
                        label: 'Trigger Payout',
                        size: KMButtonSize.small,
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
