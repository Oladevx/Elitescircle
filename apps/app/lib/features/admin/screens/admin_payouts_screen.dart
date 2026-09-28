import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/core/utils/safe_parse.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_card.dart';
import 'package:elites_circle_app/shared/widgets/ec_modal.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';

/// Admin Payouts — backed by Supabase `payouts` table.
class AdminPayoutsScreen extends StatefulWidget {
  const AdminPayoutsScreen({super.key});

  @override
  State<AdminPayoutsScreen> createState() => _AdminPayoutsScreenState();
}

class _AdminPayoutsScreenState extends State<AdminPayoutsScreen> {
  List<Map<String, dynamic>> _balances = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final rows = await Supabase.instance.client
          .from('payouts')
          .select('*')
          .order('created_at', ascending: false)
          .limit(200);
      if (!mounted) return;
      // Aggregate per-mentor payable balances client-side for display.
      final Map<String, Map<String, dynamic>> byMentor = {};
      for (final r in (rows as List).cast<Map>()) {
        final m = Map<String, dynamic>.from(r);
        final mid = (m['mentor_id'] ?? m['mentorId'] ?? 'unknown') as String;
        final gross = (m['gross_cents'] ?? m['amount_cents'] ?? 0) as int;
        final status = (m['status'] ?? 'pending') as String;
        final entry = byMentor.putIfAbsent(mid, () => {
              'mentorId': mid,
              'mentorName': m['mentor_name'] ?? m['mentorName'] ?? mid,
              'ministryName': m['ministry_name'] ?? m['ministryName'] ?? '',
              'grossCents': 0,
              'feesCents': 0,
              'netBalanceCents': 0,
              'payoutsPaidCents': 0,
            });
        final fee = (m['fee_cents'] ?? (gross * 0.1).round()) as int;
        entry['grossCents'] = (entry['grossCents'] as int) + gross;
        entry['feesCents'] = (entry['feesCents'] as int) + fee;
        if (status == 'paid') {
          entry['payoutsPaidCents'] = (entry['payoutsPaidCents'] as int) + (gross - fee);
        } else {
          entry['netBalanceCents'] = (entry['netBalanceCents'] as int) + (gross - fee);
        }
      }
      setState(() {
        _balances = byMentor.values.toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  void _triggerPayout(Map<String, dynamic> mentor) {
    final netCents = mentor['netBalanceCents'] as int;
    if (netCents <= 0) {
      ECSnackbar.show(context, message: 'No payable balance available for this mentor.');
      return;
    }
    final netStr = formatCents(netCents, currency: 'USD');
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
            'Confirming will insert a paid payout record of $netStr for audit.',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ],
      ),
      actions: [
        ECButton(label: 'Cancel', variant: ECButtonVariant.ghost, onPressed: () => Navigator.of(context).pop()),
        ECButton(
          label: 'Confirm & Pay ($netStr)',
          onPressed: () async {
            try {
              await Supabase.instance.client.from('payouts').insert({
                'mentor_id': mentor['mentorId'],
                'amount_cents': netCents,
                'gross_cents': netCents,
                'currency': 'USD',
                'status': 'paid',
                'paid_at': DateTime.now().toIso8601String(),
              });
              if (context.mounted) {
                Navigator.of(context).pop();
                ECSnackbar.show(context,
                    message: 'Payout of $netStr triggered successfully!',
                    type: ECSnackbarType.success);
              }
              _load();
            } catch (e) {
              if (context.mounted) {
                ECSnackbar.show(context, message: 'Payout failed: $e', type: ECSnackbarType.error);
              }
            }
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget body;
    if (_isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Error loading payouts: $_error'),
            const SizedBox(height: 12),
            ECButton(label: 'Retry', onPressed: _load),
          ]),
        ),
      );
    } else if (_balances.isEmpty) {
      body = const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Text('No payout balances yet. Mentor earnings will appear here once transactions are processed.'),
        ),
      );
    } else {
      body = RefreshIndicator(
        onRefresh: _load,
        child: ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: _balances.length,
          itemBuilder: (context, index) {
            final item = _balances[index];
            final gross = formatCents((item['grossCents'] as int));
            final fee = formatCents((item['feesCents'] as int));
            final net = formatCents((item['netBalanceCents'] as int));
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
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Text('Platform Fee (10%): $fee', style: theme.textTheme.bodySmall),
                        Text('Net Payable: $net',
                            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payouts & Platform Fees'),
        actions: [IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _load)],
      ),
      body: body,
    );
  }
}
