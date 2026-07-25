import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/features/reviews/repositories/reviews_repository.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_snackbar.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_text_field.dart';

class ReviewSubmissionModal extends StatefulWidget {
  const ReviewSubmissionModal({
    required this.programId,
    required this.mentorId,
    required this.programTitle,
    super.key,
  });

  final String programId;
  final String mentorId;
  final String programTitle;

  @override
  State<ReviewSubmissionModal> createState() => _ReviewSubmissionModalState();
}

class _ReviewSubmissionModalState extends State<ReviewSubmissionModal> {
  int _rating = 5;
  final _commentController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    final comment = _commentController.text.trim();
    if (comment.isEmpty) {
      ECSnackbar.show(context, message: 'Please write a brief comment describing your experience.');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final repo = ReviewsRepository();
      await repo.submitReview(
        programId: widget.programId,
        mentorId: widget.mentorId,
        rating: _rating,
        comment: comment,
      );

      if (mounted) {
        Navigator.pop(context, true);
        ECSnackbar.show(
          context,
          message: '🌟 Review submitted! Mentor public rating & profile reputation updated.',
        );
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(
          context,
          message: e.toString().replaceAll('Exception: ', ''),
          type: ECSnackbarType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.star_rate_rounded, color: Colors.amber, size: 28),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Rate & Review Cohort',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              widget.programTitle,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
            ),
            const SizedBox(height: AppSpacing.lg),

            // 5-Star Interactive Rating Selector
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final starValue = index + 1;
                return IconButton(
                  iconSize: 36,
                  icon: Icon(
                    starValue <= _rating ? Icons.star_rounded : Icons.star_border_rounded,
                    color: Colors.amber,
                  ),
                  onPressed: () => setState(() => _rating = starValue),
                );
              }),
            ),
            const SizedBox(height: AppSpacing.md),

            ECTextField(
              controller: _commentController,
              label: 'Your Program Testimonial',
              hint: 'Describe how this mentorship impacted your career, leadership, and spiritual walk...',
              maxLines: 4,
            ),
            const SizedBox(height: AppSpacing.md),

            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Row(
                children: [
                  Icon(Icons.shield_rounded, size: 16, color: Colors.purple),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Review Integrity: Mentors cannot delete reviews. Content disputes route through Loop 26 moderation.',
                      style: TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: AppSpacing.md),
                ECButton(
                  label: 'Submit Review',
                  isLoading: _isSubmitting,
                  onPressed: _submitReview,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
