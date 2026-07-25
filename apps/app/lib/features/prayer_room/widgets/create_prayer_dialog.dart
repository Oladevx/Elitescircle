import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/features/prayer_room/repositories/prayer_room_repository.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_snackbar.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_text_field.dart';

class CreatePrayerDialog extends StatefulWidget {
  const CreatePrayerDialog({super.key});

  @override
  State<CreatePrayerDialog> createState() => _CreatePrayerDialogState();
}

class _CreatePrayerDialogState extends State<CreatePrayerDialog> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  bool _isAnonymous = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();

    if (title.isEmpty || body.isEmpty) {
      ECSnackbar.show(context, message: 'Please enter both title and prayer details.');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final repo = PrayerRoomRepository();
      await repo.createPrayerRequest(
        title: title,
        body: body,
        isAnonymous: _isAnonymous,
      );

      if (mounted) {
        Navigator.pop(context, true);
        ECSnackbar.show(
          context,
          message: _isAnonymous
              ? 'Prayer request published anonymously to the global Prayer Wall.'
              : 'Prayer request published to the global Prayer Wall.',
        );
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context, message: 'Failed to post prayer request: $e', type: ECSnackbarType.error);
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
          Icon(Icons.volunteer_activism_rounded, color: Colors.purple),
          SizedBox(width: AppSpacing.sm),
          Text('Submit Prayer Request'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ECTextField(
              controller: _titleController,
              label: 'Prayer Intent Title',
              hint: 'e.g. Wisdom for Leadership Team...',
            ),
            const SizedBox(height: AppSpacing.md),
            ECTextField(
              controller: _bodyController,
              label: 'Prayer Details',
              hint: 'Share your prayer request details...',
              maxLines: 4,
            ),
            const SizedBox(height: AppSpacing.md),

            // Anonymity Toggle
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: SwitchListTile(
                value: _isAnonymous,
                activeColor: Theme.of(context).colorScheme.primary,
                title: const Text(
                  'Post Anonymously',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                subtitle: const Text(
                  'Author identity will be masked at the database level from all users & mentors.',
                  style: TextStyle(fontSize: 12),
                ),
                onChanged: (val) => setState(() => _isAnonymous = val),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ECButton(
          label: 'Publish Request',
          isLoading: _isSubmitting,
          onPressed: _submit,
        ),
      ],
    );
  }
}
