import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_badge.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_card.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_modal.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_snackbar.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_text_field.dart';

/// Mentor Profile Editor Screen (Loop 6)
class MentorProfileEditorScreen extends ConsumerStatefulWidget {
  const MentorProfileEditorScreen({super.key});

  @override
  ConsumerState<MentorProfileEditorScreen> createState() =>
      _MentorProfileEditorScreenState();
}

class _MentorProfileEditorScreenState
    extends ConsumerState<MentorProfileEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ministryController = TextEditingController();
  final _bioController = TextEditingController();
  final _testimonyController = TextEditingController();
  final _refDetailsController = TextEditingController();

  final List<String> _testimonies = [];
  String _status = 'unverified'; // 'unverified' | 'pending' | 'verified' | 'rejected'
  String? _rejectionReason;

  @override
  void dispose() {
    _ministryController.dispose();
    _bioController.dispose();
    _testimonyController.dispose();
    _refDetailsController.dispose();
    super.dispose();
  }

  void _addTestimony() {
    if (_testimonyController.text.trim().isNotEmpty) {
      if (_testimonies.length >= 5) {
        KMSnackbar.show(context, message: 'Maximum 5 testimonies allowed');
        return;
      }
      setState(() {
        _testimonies.add(_testimonyController.text.trim());
        _testimonyController.clear();
      });
    }
  }

  void _submitVerification() {
    KMModal.show<void>(
      context: context,
      title: 'Submit for Verification',
      child: Column(
        children: [
          const Text(
            'Please provide references, ordination credentials, or ministry background details for admin verification review.',
          ),
          const SizedBox(height: AppSpacing.md),
          KMTextField(
            controller: _refDetailsController,
            label: 'Credentials & References',
            hint: 'e.g. Church denomination, Senior Pastor reference contact, website...',
            maxLines: 4,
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
          label: 'Submit Application',
          onPressed: () {
            if (_refDetailsController.text.trim().isEmpty) {
              KMSnackbar.show(context, message: 'Please enter verification details');
              return;
            }
            setState(() {
              _status = 'pending';
              _rejectionReason = null;
            });
            Navigator.of(context).pop();
            KMSnackbar.show(
              context,
              message: 'Verification application submitted for admin review!',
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

    KMBadgeVariant badgeVariant;
    String statusLabel;

    switch (_status) {
      case 'verified':
        badgeVariant = KMBadgeVariant.success;
        statusLabel = 'Verified Mentor';
      case 'pending':
        badgeVariant = KMBadgeVariant.warning;
        statusLabel = 'Verification Pending Review';
      case 'rejected':
        badgeVariant = KMBadgeVariant.error;
        statusLabel = 'Verification Rejected';
      case 'unverified':
      default:
        badgeVariant = KMBadgeVariant.outline;
        statusLabel = 'Unverified (Free & Draft Programs Only)';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Mentor Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.remove_red_eye_outlined),
            onPressed: () {
              KMSnackbar.show(context, message: 'Opening Public Profile Preview');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Verification Banner Card
                  KMCard(
                    title: 'Verification Status',
                    action: KMBadge(label: statusLabel, variant: badgeVariant),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_status == 'unverified') ...[
                          Text(
                            'Unverified mentors can create draft and free programs. To publish paid mentorship programs, submit for verification.',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          KMButton(
                            label: 'Apply for Mentor Verification',
                            size: KMButtonSize.small,
                            onPressed: _submitVerification,
                          ),
                        ] else if (_status == 'pending') ...[
                          Text(
                            'Your verification application is currently being reviewed by platform admins. You will be notified upon approval.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ] else if (_status == 'rejected') ...[
                          Text(
                            'Rejection Reason: ${_rejectionReason ?? "Information incomplete."}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          KMButton(
                            label: 'Re-submit Verification',
                            size: KMButtonSize.small,
                            onPressed: _submitVerification,
                          ),
                        ] else if (_status == 'verified') ...[
                          Text(
                            'Congratulations! Your profile is verified. You have full access to publish paid programs and accept bookings.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppTheme.successLight,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  // Ministry Info Section
                  Text('Ministry Details', style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.md),
                  KMTextField(
                    controller: _ministryController,
                    label: 'Ministry / Organization Name',
                    hint: 'e.g. Grace Discipleship Ministries',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  KMTextField(
                    controller: _bioController,
                    label: 'Ministry Bio',
                    hint: 'Describe your calling, experience, and mentorship focus...',
                    maxLines: 4,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  // Testimonies Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Testimonies & Endorsements', style: theme.textTheme.titleMedium),
                      Text('${_testimonies.length}/5', style: theme.textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: KMTextField(
                          controller: _testimonyController,
                          hint: 'Add a student/pastoral testimony...',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      KMButton(
                        label: 'Add',
                        onPressed: _addTestimony,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ..._testimonies.map(
                    (t) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.format_quote_rounded),
                        title: Text(t),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, size: 20),
                          onPressed: () => setState(() => _testimonies.remove(t)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  KMButton(
                    label: 'Save Profile Changes',
                    fullWidth: true,
                    onPressed: () {
                      KMSnackbar.show(
                        context,
                        message: 'Profile changes saved successfully!',
                        type: KMSnackbarType.success,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
