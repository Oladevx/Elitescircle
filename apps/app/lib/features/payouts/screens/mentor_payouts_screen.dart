import 'package:flutter/material.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_card.dart';

/// Mentor Payouts & Revenue History Screen (Loop 15)
class MentorPayoutsScreen extends StatefulWidget {
  const MentorPayoutsScreen({super.key});

  @override
  State<MentorPayoutsScreen> createState() => _MentorPayoutsScreenState();
}

class _MentorPayoutsScreenState extends State<MentorPayoutsScreen> {
  final Map<String, dynamic> _earningsSummary = {
    'grossRevenueCents': 0,
    'platformFeeCents': 0,
    'netEarnedCents': 0,
    'paidOutCents': 0,
    'pendingPayableCents': 0,
  };

  final List<Map<String, dynamic>> _payoutHistory = [];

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
                      const ECBadge(
                        label: '10% PLATFORM FEE',
                        variant: ECBadgeVariant.outline,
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
                child: ECCard(
                  title: 'Payout — $amountStr',
                  subtitle: '${item['method']} • Ref: ${item['referenceId']}',
                  action: const ECBadge(
                    label: 'PAID',
                    variant: ECBadgeVariant.success,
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
