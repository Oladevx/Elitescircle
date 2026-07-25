import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/features/moderation/repositories/moderation_repository.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_snackbar.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_text_field.dart';

class ReportDialog extends StatefulWidget {
  const ReportDialog({
    required this.targetType,
    required this.targetId,
    super.key,
  });

  final String targetType; // 'discussion' or 'comment'
  final String targetId;

  @override
  State<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<ReportDialog> {
  final _reasonController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    final reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      ECSnackbar.show(context, message: 'Please provide a reason for reporting.');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final repo = ModerationRepository();
      await repo.submitReport(
        targetType: widget.targetType,
        targetId: widget.targetId,
        reason: reason,
      );

      if (mounted) {
        Navigator.pop(context);
        ECSnackbar.show(
          context,
          message: 'Report submitted to Admin Moderation Queue for review.',
        );
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(
          context,
          message: 'Failed to submit report: $e',
          type: ECSnackbarType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: const [
          Icon(Icons.flag_rounded, color: Colors.red),
          SizedBox(width: AppSpacing.xs),
          Text('Report Content'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Please specify why this content violates community guidelines:',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          ECTextField(
            controller: _reasonController,
            hint: 'Describe reason (spam, harassment, inappropriate content)...',
            maxLines: 3,
            autofocus: true,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ECButton(
          label: 'Submit Report',
          variant: ECButtonVariant.danger,
          isLoading: _isSubmitting,
          onPressed: _submitReport,
        ),
      ],
    );
  }
}
