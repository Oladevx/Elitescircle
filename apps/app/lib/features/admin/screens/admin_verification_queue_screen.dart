import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_card.dart';
import 'package:elites_circle_app/shared/widgets/ec_empty_state.dart';
import 'package:elites_circle_app/shared/widgets/ec_modal.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';

/// Admin Verification Queue — backed by Supabase `mentor_verifications`.
class AdminVerificationQueueScreen extends ConsumerStatefulWidget {
  const AdminVerificationQueueScreen({super.key});

  @override
  ConsumerState<AdminVerificationQueueScreen> createState() =>
      _AdminVerificationQueueScreenState();
}

class _AdminVerificationQueueScreenState
    extends ConsumerState<AdminVerificationQueueScreen> {
  final _rejectReasonController = TextEditingController();
  List<Map<String, dynamic>> _pendingQueue = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _rejectReasonController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      List rows;
      try {
        rows = await Supabase.instance.client
            .from('mentor_verifications')
            .select('*')
            .eq('status', 'pending')
            .order('created_at', ascending: false)
            .limit(100) as List;
      } catch (_) {
        rows = await Supabase.instance.client
            .from('verifications')
            .select('*')
            .eq('status', 'pending')
            .order('created_at', ascending: false)
            .limit(100) as List;
      }
      if (!mounted) return;
      setState(() {
        _pendingQueue = rows.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  Future<void> _setStatus(Map<String, dynamic> item, String status, {String? reason}) async {
    final String id = '${item['id']}';
    try {
      try {
        await Supabase.instance.client.from('mentor_verifications').update({
          'status': status,
          if (reason != null) 'rejection_reason': reason,
          'reviewed_at': DateTime.now().toIso8601String(),
        }).eq('id', id);
      } catch (_) {
        await Supabase.instance.client.from('verifications').update({
          'status': status,
          if (reason != null) 'rejection_reason': reason,
          'reviewed_at': DateTime.now().toIso8601String(),
        }).eq('id', id);
      }
      _load();
      if (mounted) {
        ECSnackbar.show(context,
            message: status == 'approved'
                ? 'Approved ${item['name'] ?? item['email'] ?? id} as Verified Mentor.'
                : 'Rejected ${item['name'] ?? item['email'] ?? id}. Audit log recorded.',
            type: status == 'approved' ? ECSnackbarType.success : ECSnackbarType.error);
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context, message: 'Update failed: $e', type: ECSnackbarType.error);
      }
    }
  }

  void _approve(Map<String, dynamic> item) => _setStatus(item, 'approved');

  void _showRejectModal(Map<String, dynamic> item) {
    _rejectReasonController.clear();
    ECModal.show<void>(
      context: context,
      title: 'Reject Mentor Verification',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rejecting verification for ${item['name'] ?? item['email'] ?? ''}. Please provide a mandatory clear reason which will be emailed to the mentor.',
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
              ECSnackbar.show(context,
                  message: 'Rejection reason is mandatory.',
                  type: ECSnackbarType.error);
              return;
            }
            Navigator.of(context).pop();
            _setStatus(item, 'rejected', reason: _rejectReasonController.text.trim());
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
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Error loading queue: $_error'),
          const SizedBox(height: 12),
          ECButton(label: 'Retry', onPressed: _load),
        ]),
      );
    } else if (_pendingQueue.isEmpty) {
      body = const ECEmptyState(
        title: 'Verification Queue Clean',
        message: 'There are no pending mentor verification submissions to review.',
        icon: Icons.check_circle_outline_rounded,
      );
    } else {
      body = RefreshIndicator(
        onRefresh: _load,
        child: ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: _pendingQueue.length,
          itemBuilder: (context, index) {
            final item = _pendingQueue[index];
            final name = (item['name'] ?? item['display_name'] ?? item['email'] ?? 'Applicant') as String;
            final ministry = (item['ministry'] ?? item['ministry_name'] ?? '') as String;
            final date = (item['created_at'] ?? item['date'] ?? '') as String;
            final email = (item['email'] ?? '') as String;
            final details = (item['details'] ?? item['credentials'] ?? item['bio'] ?? '') as String;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: ECCard(
                title: name,
                subtitle: '$ministry • Submitted: $date',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Applicant Email:', style: theme.textTheme.labelSmall),
                    Text(email, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Text('Credentials & References:', style: theme.textTheme.labelSmall),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                      ),
                      child: Text(details, style: theme.textTheme.bodySmall),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ECButton(label: 'Reject', variant: ECButtonVariant.danger, size: ECButtonSize.small, onPressed: () => _showRejectModal(item)),
                        const SizedBox(width: AppSpacing.sm),
                        ECButton(label: 'Approve & Verify', size: ECButtonSize.small, onPressed: () => _approve(item)),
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
        title: const Text('Mentor Verification Queue'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _load),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: ECBadge(label: '${_pendingQueue.length} Pending', variant: ECBadgeVariant.warning),
          ),
        ],
      ),
      body: body,
    );
  }
}
