import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/core/utils/safe_parse.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_card.dart';
import 'package:elites_circle_app/shared/widgets/ec_empty_state.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';

/// Mentor Payouts — backed by Supabase `payouts` table.
class MentorPayoutsScreen extends StatefulWidget {
  const MentorPayoutsScreen({super.key});

  @override
  State<MentorPayoutsScreen> createState() => _MentorPayoutsScreenState();
}

class _MentorPayoutsScreenState extends State<MentorPayoutsScreen> {
  List<Map<String, dynamic>> _payouts = [];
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
      final user = Supabase.instance.client.auth.currentUser;
      var query = Supabase.instance.client.from('payouts').select('*');
      if (user != null) query = query.eq('mentor_id', user.id);
      final rows = await query.order('created_at', ascending: false).limit(100);
      if (!mounted) return;
      setState(() {
        _payouts = (rows as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    int gross = 0, fees = 0, paid = 0, pending = 0;
    for (final p in _payouts) {
      final g = (p['gross_cents'] ?? p['amount_cents'] ?? 0) as int;
      final f = (p['fee_cents'] ?? (g * 0.1).round()) as int;
      final status = (p['status'] ?? 'pending') as String;
      gross += g;
      fees += f;
      if (status == 'paid') {
        paid += (g - f);
      } else {
        pending += (g - f);
      }
    }

    Widget history;
    if (_isLoading) {
      history = const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      history = Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Error loading payouts: $_error'),
          const SizedBox(height: 12),
          ECButton(label: 'Retry', onPressed: _load),
        ]),
      );
    } else if (_payouts.isEmpty) {
      history = const ECEmptyState(
        title: 'No Payouts Yet',
        message: 'Your mentor earnings and payout history will appear here once transactions are processed.',
        icon: Icons.payments_outlined,
      );
    } else {
      history = Column(
        children: [
          for (final item in _payouts)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: ECCard(
                title: 'Payout — ${formatCents((item['amount_cents'] ?? item['gross_cents'] ?? 0) as int, currency: (item['currency'] ?? 'USD') as String)}',
                subtitle: '${item['method'] ?? item['destination'] ?? 'bank'} • Ref: ${item['reference_id'] ?? item['referenceId'] ?? item['id']}',
                action: ECBadge(
                  label: ((item['status'] ?? 'pending') as String).toUpperCase(),
                  variant: (item['status'] ?? '') == 'paid' ? ECBadgeVariant.success : ECBadgeVariant.warning,
                ),
                child: Text('Processed on ${item['created_at'] ?? item['date'] ?? ''}',
                    style: theme.textTheme.bodySmall),
              ),
            ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Revenue & Payouts'),
        actions: [IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _load)],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                            Text(formatCents(pending),
                                style: theme.textTheme.headlineMedium?.copyWith(
                                    color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const ECBadge(label: '10% PLATFORM FEE', variant: ECBadgeVariant.outline),
                      ],
                    ),
                    const Divider(height: AppSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Gross Revenue: ${formatCents(gross)}', style: theme.textTheme.bodySmall),
                        Text('Paid Out: ${formatCents(paid)}', style: theme.textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Platform Fee: ${formatCents(fees)}', style: theme.textTheme.bodySmall),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Payout History',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.md),
              history,
            ],
          ),
        ),
      ),
    );
  }
}
