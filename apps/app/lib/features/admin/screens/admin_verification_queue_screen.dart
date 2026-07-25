import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_badge.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_card.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_empty_state.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_modal.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_snackbar.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_text_field.dart';

/// Admin Verification Queue Screen (Loop 9)
class AdminVerificationQueueScreen extends ConsumerStatefulWidget {
  const AdminVerificationQueueScreen({super.key});

  @override
  ConsumerState<AdminVerificationQueueScreen> createState() =>
      _AdminVerificationQueueScreenState();
}

class _AdminVerificationQueueScreenState
    extends ConsumerState<AdminVerificationQueueScreen> {
  final _rejectReasonController = TextEditingController();

  final List<Map<String, String>> _pendingQueue = [
    {
      'id': 'm1',
      'name': 'Pastor David Okon',
      'email': 'david.okon@gracechurch.org',
      'ministry': 'Grace Discipleship Ministries',
      'details': 'Ordained pastor for 12 years at Grace Tabernacle, Lagos. Ref: Bishop Samuel (samuel@gracetabernacle.org). Website: gracetabernacle.org',
      'date': '2026-07-23 18:30',
    },
    {
      'id': 'm2',
      'name': 'Dr. Elizabeth Mensah',
      'email': 'elizabeth.m@eliteslead.org',
      'ministry': 'Elites Leadership Academy',
      'details': 'Author & leadership coach. Former Dean of Theology at Accra Bible College. Reference: info@accrabible.edu.gh',
      'date': '2026-07-23 21:15',
    },
  ];

  @override
  void dispose() {
    _rejectReasonController.dispose();
    super.dispose();
  }

  void _approve(Map<String, String> item) {
    setState(() {
      _pendingQueue.removeWhere((i) => i['id'] == item['id']);
    });
    ECSnackbar.show(
      context,
      message: 'Approved ${item['name']} as Verified Mentor. Audit log written.',
      type: ECSnackbarType.success,
    );
  }

  void _showRejectModal(Map<String, String> item) {
    _rejectReasonController.clear();
    ECModal.show<void>(
      context: context,
      title: 'Reject Mentor Verification',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rejecting verification for ${item['name']}. Please provide a mandatory clear reason which will be emailed to the mentor.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          ECTextField(
            controller: _rejectReasonController,
            label: 'Rejection Reason (Mandatory)',
            hint: 'e.g. Reference contact unverified, insufficient credentials...',
            maxLines: 3,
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
          label: 'Reject Verification',
          variant: ECButtonVariant.danger,
          onPressed: () {
            if (_rejectReasonController.text.trim().isEmpty) {
              ECSnackbar.show(
                context,
                message: 'Rejection reason is mandatory.',
                type: ECSnackbarType.error,
              );
              return;
            }
            setState(() {
              _pendingQueue.removeWhere((i) => i['id'] == item['id']);
            });
            Navigator.of(context).pop();
            ECSnackbar.show(
              context,
              message: 'Rejected ${item['name']}. Audit log recorded.',
              type: ECSnackbarType.error,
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
        title: const Text('Mentor Verification Queue'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: ECBadge(
              label: '${_pendingQueue.length} Pending',
              variant: ECBadgeVariant.warning,
            ),
          ),
        ],
      ),
      body: _pendingQueue.isEmpty
          ? const ECEmptyState(
              title: 'Verification Queue Clean',
              message: 'There are no pending mentor verification submissions to review.',
              icon: Icons.check_circle_outline_rounded,
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: _pendingQueue.length,
              itemBuilder: (context, index) {
                final item = _pendingQueue[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: ECCard(
                    title: item['name'],
                    subtitle: '${item['ministry']} • Submitted: ${item['date']}',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Applicant Email:', style: theme.textTheme.labelSmall),
                        Text(item['email']!, style: theme.textTheme.bodyMedium),
                        const SizedBox(height: AppSpacing.sm),
                        Text('Credentials & References:', style: theme.textTheme.labelSmall),
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                          ),
                          child: Text(item['details']!, style: theme.textTheme.bodySmall),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ECButton(
                              label: 'Reject',
                              variant: ECButtonVariant.danger,
                              size: ECButtonSize.small,
                              onPressed: () => _showRejectModal(item),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            ECButton(
                              label: 'Approve & Verify',
                              size: ECButtonSize.small,
                              onPressed: () => _approve(item),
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
