import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_badge.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_card.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_modal.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_snackbar.dart';

/// Mentor Coupons Management Screen (Loop 16)
class MentorCouponsScreen extends StatefulWidget {
  const MentorCouponsScreen({super.key});

  @override
  State<MentorCouponsScreen> createState() => _MentorCouponsScreenState();
}

class _MentorCouponsScreenState extends State<MentorCouponsScreen> {
  final List<Map<String, dynamic>> _coupons = [
    {
      'id': 'c1',
      'code': 'KINGDOM20',
      'discountType': 'percentage',
      'discountValue': 20, // 20%
      'maxRedemptions': 50,
      'redemptionCount': 12,
      'isActive': true,
      'expiresAt': '2026-12-31',
    },
    {
      'id': 'c2',
      'code': 'EARLYBIRD15',
      'discountType': 'fixed_cents',
      'discountValue': 1500, // $15.00
      'maxRedemptions': 10,
      'redemptionCount': 10, // Max reached
      'isActive': false,
      'expiresAt': '2026-06-30',
    },
  ];

  void _showCreateCouponModal() {
    final codeController = TextEditingController();
    final valueController = TextEditingController();
    var discountType = 'percentage';

    KMModal.show<void>(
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
        ],
      ),
      actions: [
        KMButton(
          label: 'Cancel',
          variant: KMButtonVariant.ghost,
          onPressed: () => Navigator.of(context).pop(),
        ),
        KMButton(
          label: 'Create Coupon',
          onPressed: () {
            if (codeController.text.trim().isEmpty || valueController.text.trim().isEmpty) {
              KMSnackbar.show(context, message: 'Please complete all required fields.');
              return;
            }

            final code = codeController.text.trim().toUpperCase();
            final val = int.tryParse(valueController.text.trim()) ?? 10;
            final formattedVal = discountType == 'fixed_cents' ? val * 100 : val;

            setState(() {
              _coupons.insert(0, {
                'id': 'c_${DateTime.now().millisecondsSinceEpoch}',
                'code': code,
                'discountType': discountType,
                'discountValue': formattedVal,
                'maxRedemptions': 100,
                'redemptionCount': 0,
                'isActive': true,
                'expiresAt': '2026-12-31',
              });
            });

            Navigator.of(context).pop();
            KMSnackbar.show(
              context,
              message: 'Coupon $code created successfully!',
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
        title: const Text('Promotional Coupons'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: _showCreateCouponModal,
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: _coupons.length,
        itemBuilder: (context, index) {
          final item = _coupons[index];
          final isPercent = item['discountType'] == 'percentage';
          final discountStr = isPercent
              ? '${item['discountValue']}% OFF'
              : '\$${((item['discountValue'] as int) / 100).toStringAsFixed(2)} OFF';

          final isMaxed = (item['redemptionCount'] as int) >= (item['maxRedemptions'] as int);
          final isActive = (item['isActive'] as bool) && !isMaxed;

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: KMCard(
              title: item['code'] as String,
              subtitle: 'Discount: $discountStr • Expires: ${item['expiresAt']}',
              action: KMBadge(
                label: isMaxed
                    ? 'MAXED OUT'
                    : (isActive ? 'ACTIVE' : 'INACTIVE'),
                variant: isActive ? KMBadgeVariant.success : KMBadgeVariant.error,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Redemptions: ${item['redemptionCount']} / ${item['maxRedemptions']}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  Switch(
                    value: item['isActive'] as bool,
                    onChanged: (val) {
                      setState(() {
                        item['isActive'] = val;
                      });
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateCouponModal,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Coupon'),
      ),
    );
  }
}
