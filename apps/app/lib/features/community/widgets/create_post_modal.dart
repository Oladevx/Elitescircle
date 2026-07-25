import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/features/community/providers/community_providers.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_snackbar.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_text_field.dart';

class CreatePostModal extends ConsumerStatefulWidget {
  const CreatePostModal({
    required this.mentorshipId,
    required this.userRole,
    required this.canWrite,
    super.key,
  });

  final String mentorshipId;
  final String userRole;
  final bool canWrite;

  @override
  ConsumerState<CreatePostModal> createState() => _CreatePostModalState();
}

class _CreatePostModalState extends ConsumerState<CreatePostModal> {
  final _bodyController = TextEditingController();
  String _selectedType = 'discussion';
  bool _isSubmitting = false;

  bool get _isMentor => widget.userRole == 'mentor' || widget.userRole == 'admin';

  @override
  void dispose() {
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final body = _bodyController.text.trim();
    if (body.isEmpty) {
      ECSnackbar.show(context, message: 'Please enter post content.');
      return;
    }

    if (!widget.canWrite) {
      ECSnackbar.show(
        context,
        message: 'Write access disabled: Departed students have read-only history access.',
        type: ECSnackbarType.error,
      );
      return;
    }

    if (_selectedType == 'announcement' && !_isMentor) {
      ECSnackbar.show(
        context,
        message: 'Unauthorized: Only mentors can post announcements.',
        type: ECSnackbarType.error,
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final repo = ref.read(communityRepositoryProvider);
      await repo.createDiscussion(
        mentorshipId: widget.mentorshipId,
        type: _selectedType,
        body: body,
        userRole: widget.userRole,
      );

      if (mounted) {
        Navigator.pop(context);
        ECSnackbar.show(context, message: 'Post published to live community feed!');
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context, message: 'Error creating post: $e', type: ECSnackbarType.error);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Create Community Post',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Post Type Selection Chips
          Text(
            'Post Category',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('💬 Discussion'),
                selected: _selectedType == 'discussion',
                onSelected: (sel) {
                  if (sel) setState(() => _selectedType = 'discussion');
                },
              ),
              ChoiceChip(
                label: const Text('🙌 Testimony'),
                selected: _selectedType == 'testimony',
                onSelected: (sel) {
                  if (sel) setState(() => _selectedType = 'testimony');
                },
              ),
              ChoiceChip(
                label: Text(
                  _isMentor ? '📢 Announcement' : '📢 Announcement (Mentor Only)',
                ),
                selected: _selectedType == 'announcement',
                onSelected: _isMentor
                    ? (sel) {
                        if (sel) setState(() => _selectedType = 'announcement');
                      }
                    : null, // Disabled for students
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Content Field
          ECTextField(
            controller: _bodyController,
            label: 'Share your thoughts, question, or win...',
            hint: 'Type here...',
            maxLines: 5,
          ),
          const SizedBox(height: AppSpacing.lg),

          ECButton(
            label: 'Publish Live Post',
            isLoading: _isSubmitting,
            onPressed: widget.canWrite ? _submit : null,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}
