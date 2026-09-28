import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/core/utils/safe_parse.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_card.dart';
import 'package:elites_circle_app/shared/widgets/ec_empty_state.dart';
import 'package:elites_circle_app/shared/widgets/ec_modal.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';

/// Mentor Coupons Management Screen — backed by Supabase `coupons` table.
class MentorCouponsScreen extends StatefulWidget {
  const MentorCouponsScreen({super.key});

  @override
  State<MentorCouponsScreen> createState() => _MentorCouponsScreenState();
}

class _MentorCouponsScreenState extends State<MentorCouponsScreen> {
  List<Map<String, dynamic>> _coupons = [];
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
          .from('coupons')
          .select('*')
          .order('created_at', ascending: false)
          .limit(100);
      if (!mounted) return;
      setState(() {
        _coupons = (rows as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  void _showCreateCouponModal() {
    final codeController = TextEditingController();
    final valueController = TextEditingController();
    final maxController = TextEditingController();
    final expiryController = TextEditingController();
    var discountType = 'percentage';

    ECModal.show<void>(
      context: context,
      title: 'Create Promo Coupon',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: codeController,
            decoration: const InputDecoration(
              labelText: 'Coupon Code (e.g. SUMMER30)',
              hintText: 'SUMMER30',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: discountType,
            decoration: const InputDecoration(labelText: 'Discount Type'),
            items: const [
              DropdownMenuItem(value: 'percentage', child: Text('Percentage Discount (%)')),
              DropdownMenuItem(value: 'fixed_cents', child: Text(r'Fixed USD Amount ($)')),
            ],
            onChanged: (val) {
              if (val != null) discountType = val;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: valueController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Discount Value',
              hintText: r'20 for 20% off or 15 for $15 off',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: maxController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Max redemptions (required)',
              hintText: 'e.g. 50',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: expiryController,
            keyboardType: TextInputType.datetime,
            decoration: const InputDecoration(
              labelText: 'Expiry date YYYY-MM-DD (required)',
              hintText: '2026-06-30',
            ),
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
          label: 'Create Coupon',
          onPressed: () async {
            if (codeController.text.trim().isEmpty ||
                valueController.text.trim().isEmpty ||
                maxController.text.trim().isEmpty ||
                expiryController.text.trim().isEmpty) {
              ECSnackbar.show(context,
                  message: 'All fields including max redemptions and expiry are required.',
                  type: ECSnackbarType.error);
              return;
            }
            final code = codeController.text.trim().toUpperCase();
            final val = int.tryParse(valueController.text.trim()) ?? 10;
            final maxRed = int.tryParse(maxController.text.trim());
            final expiry = DateTime.tryParse(expiryController.text.trim());
            if (maxRed == null || maxRed <= 0 || expiry == null) {
              ECSnackbar.show(context,
                  message: 'Enter a valid max redemption count and expiry date.',
                  type: ECSnackbarType.error);
              return;
            }
            final formattedVal = discountType == 'fixed_cents' ? val * 100 : val;
            try {
              await Supabase.instance.client.from('coupons').insert({
                'code': code,
                'discount_type': discountType,
                'discount_value': formattedVal,
                'max_redemptions': maxRed,
                'redemption_count': 0,
                'is_active': true,
                'expires_at': expiry.toIso8601String(),
              });
              if (context.mounted) {
                Navigator.of(context).pop();
                ECSnackbar.show(context,
                    message: 'Coupon $code created successfully!',
                    type: ECSnackbarType.success);
              }
              _load();
            } catch (e) {
              if (context.mounted) {
                ECSnackbar.show(context,
                    message: 'Create failed: $e', type: ECSnackbarType.error);
              }
            }
          },
        ),
      ],
    );
  }

  Future<void> _toggleActive(Map<String, dynamic> item, bool val) async {
    try {
      await Supabase.instance.client
          .from('coupons')
          .update({'is_active': val}).eq('id', '${item['id']}');
      _load();
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context,
            message: 'Update failed: $e', type: ECSnackbarType.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget body;
    if (_isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      body = Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Error loading coupons: $_error'),
          const SizedBox(height: 12),
          ECButton(label: 'Retry', onPressed: _load),
        ]),
      );
    } else if (_coupons.isEmpty) {
      body = ECEmptyState(
        title: 'No Promotional Coupons',
        message:
            'Create discount coupon codes for discipleship scholarships and early enrollments.',
        actionLabel: '+ Create First Coupon',
        onAction: _showCreateCouponModal,
      );
    } else {
      body = RefreshIndicator(
        onRefresh: _load,
        child: ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: _coupons.length,
          itemBuilder: (context, index) {
            final item = _coupons[index];
            final discountType = (item['discount_type'] ?? item['discountType'] ?? 'percentage') as String;
            final discountValue = (item['discount_value'] ?? item['discountValue'] ?? 0) as int;
            final maxRed = (item['max_redemptions'] ?? item['maxRedemptions'] ?? 0) as int;
            final redeemed = (item['redemption_count'] ?? item['redemptionCount'] ?? 0) as int;
            final isActive = (item['is_active'] ?? item['isActive'] ?? false) as bool;
            final expires = (item['expires_at'] ?? item['expiresAt'] ?? '') as String;
            final isPercent = discountType == 'percentage';
            final discountStr = isPercent
                ? '$discountValue% OFF'
                : '${formatCents(discountValue)} OFF';
            final isMaxed = maxRed > 0 && redeemed >= maxRed;
            final active = isActive && !isMaxed;

            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: ECCard(
                title: (item['code'] ?? '') as String,
                subtitle: 'Discount: $discountStr • Expires: $expires',
                action: ECBadge(
                  label: isMaxed ? 'MAXED OUT' : (active ? 'ACTIVE' : 'INACTIVE'),
                  variant: active ? ECBadgeVariant.success : ECBadgeVariant.error,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Redemptions: $redeemed / $maxRed',
                        style: theme.textTheme.bodyMedium),
                    Switch(
                      value: isActive,
                      onChanged: (val) => _toggleActive(item, val),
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
        title: const Text('Promotional Coupons'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _load,
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: _showCreateCouponModal,
          ),
        ],
      ),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateCouponModal,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Coupon'),
      ),
    );
  }
}
