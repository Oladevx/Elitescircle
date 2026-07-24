import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_badge.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_card.dart';

/// Mentor Payouts & Revenue History Screen (Loop 15)
class MentorPayoutsScreen extends StatefulWidget {
  const MentorPayoutsScreen({super.key});

  @override
  State<MentorPayoutsScreen> createState() => _MentorPayoutsScreenState();
}

class _MentorPayoutsScreenState extends State<MentorPayoutsScreen> {
  final Map<String, dynamic> _earningsSummary = {
    'grossRevenueCents': 270000,   // $2,700.00
    'platformFeeCents': 27000,     // $270.00 (10%)
    'netEarnedCents': 243000,       // $2,430.00
    'paidOutCents': 150000,        // $1,500.00
    'pendingPayableCents': 93000,   // $930.00
  };

  final List<Map<String, dynamic>> _payoutHistory = [
    {
      'id': 'po_1',
      'amountCents': 150000,
      'currency': 'USD',
      'status': 'paid',
      'method': 'Paystack Bank Transfer',
      'date': '2026-07-15',
      'referenceId': 'po_ref_992102',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final grossStr = '\$${((_earningsSummary['grossRevenueCents'] as int) / 100).toStringAsFixed(2)}';
    final feeStr = '\$${((_earningsSummary['platformFeeCents'] as int) / 100).toStringAsFixed(2)}';
    final pendingStr = '\$${((_earningsSummary['pendingPayableCents'] as int) / 100).toStringAsFixed(2)}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Revenue & Payouts'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Revenue Summary Banner
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Pending Payable Balance', style: theme.textTheme.bodyMedium),
                          Text(
                            pendingStr,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const KMBadge(
                        label: '10% PLATFORM FEE',
                        variant: KMBadgeVariant.outline,
                      ),
                    ],
                  ),
                  const Divider(height: AppSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Gross Revenue: $grossStr', style: theme.textTheme.bodySmall),
                      Text('Platform Fee: $feeStr', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Payout History',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.md),
            ..._payoutHistory.map((item) {
              final amountStr = '\$${((item['amountCents'] as int) / 100).toStringAsFixed(2)} ${item['currency']}';
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: KMCard(
                  title: 'Payout — $amountStr',
                  subtitle: '${item['method']} • Ref: ${item['referenceId']}',
                  action: const KMBadge(
                    label: 'PAID',
                    variant: KMBadgeVariant.success,
                  ),
                  child: Text(
                    'Processed on ${item['date']}',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
