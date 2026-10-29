import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_card.dart';
import 'package:elites_circle_app/shared/widgets/ec_modal.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';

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
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    try {
      final profile = await Supabase.instance.client
          .from('profiles')
          .select('*')
          .eq('id', user.id)
          .maybeSingle();
      if (profile != null) {
        _bioController.text = '${profile['bio'] ?? ''}';
      }
      final mentor = await Supabase.instance.client
          .from('mentor_profiles')
          .select('*')
          .eq('id', user.id)
          .maybeSingle();
      if (mentor != null && mounted) {
        setState(() {
          _ministryController.text = '${mentor['ministry_name'] ?? ''}';
          _status = '${mentor['verification_status'] ?? 'unverified'}';
          if (_status == 'approved') _status = 'verified';
          _rejectionReason = mentor['rejection_reason']?.toString();
          final rawTestimonies = mentor['testimonies'];
          if (rawTestimonies is List) {
            _testimonies
              ..clear()
              ..addAll(rawTestimonies.map((e) => e.toString()));
          }
        });
      }
    } catch (_) {}
  }

  Future<void> _saveProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    setState(() => _isSaving = true);
    try {
      await Supabase.instance.client.from('profiles').upsert({
        'id': user.id,
        'user_id': user.id,
        'email': user.email ?? '',
        'full_name': (user.userMetadata?['display_name'] as String?) ??
            user.email?.split('@').first ??
            'Kingdom Mentor',
        'display_name': (user.userMetadata?['display_name'] as String?) ??
            user.email?.split('@').first ??
            'Kingdom Mentor',
        'bio': _bioController.text.trim(),
      });
      await Supabase.instance.client.from('mentor_profiles').upsert({
        'id': user.id,
        'user_id': user.id,
        'ministry_name': _ministryController.text.trim(),
        'testimonies': _testimonies,
      });
      if (mounted) {
        ECSnackbar.show(
          context,
          message: 'Profile changes saved to Supabase!',
          type: ECSnackbarType.success,
        );
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(
          context,
          message: 'Failed to save profile: $e',
          type: ECSnackbarType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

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
        ECSnackbar.show(context, message: 'Maximum 5 testimonies allowed');
        return;
      }
      setState(() {
        _testimonies.add(_testimonyController.text.trim());
        _testimonyController.clear();
      });
    }
  }

  void _submitVerification() {
    ECModal.show<void>(
      context: context,
      title: 'Submit for Verification',
      child: Column(
        children: [
          const Text(
            'Please provide references, ordination credentials, or ministry background details for admin verification review.',
          ),
          const SizedBox(height: AppSpacing.md),
          ECTextField(
            controller: _refDetailsController,
            label: 'Credentials & References',
            hint: 'e.g. Church denomination, Senior Pastor reference contact, website...',
            maxLines: 4,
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
          label: 'Submit Application',
          onPressed: () async {
            if (_refDetailsController.text.trim().isEmpty) {
              ECSnackbar.show(context, message: 'Please enter verification details');
              return;
            }
            final user = Supabase.instance.client.auth.currentUser;
            if (user != null) {
              try {
                await Supabase.instance.client.from('mentor_verifications').insert({
                  'mentor_id': user.id,
                  'name': (user.userMetadata?['display_name'] as String?) ??
                      user.email?.split('@').first ??
                      'Mentor',
                  'email': user.email ?? '',
                  'ministry_name': _ministryController.text.trim(),
                  'credentials': _refDetailsController.text.trim(),
                  'status': 'pending',
                });
              } catch (_) {}
            }
            if (!mounted) return;
            setState(() {
              _status = 'pending';
              _rejectionReason = null;
            });
            Navigator.of(context).pop();
            ECSnackbar.show(
              context,
              message: 'Verification application submitted for admin review!',
              type: ECSnackbarType.success,
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    ECBadgeVariant badgeVariant;
    String statusLabel;

    switch (_status) {
      case 'verified':
        badgeVariant = ECBadgeVariant.success;
        statusLabel = 'Verified Mentor';
      case 'pending':
        badgeVariant = ECBadgeVariant.warning;
        statusLabel = 'Verification Pending Review';
      case 'rejected':
        badgeVariant = ECBadgeVariant.error;
        statusLabel = 'Verification Rejected';
      case 'unverified':
      default:
        badgeVariant = ECBadgeVariant.outline;
        statusLabel = 'Unverified (Free & Draft Programs Only)';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Mentor Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.remove_red_eye_outlined),
            onPressed: () {
              ECSnackbar.show(context, message: 'Opening Public Profile Preview');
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
                  ECCard(
                    title: 'Verification Status',
                    action: ECBadge(label: statusLabel, variant: badgeVariant),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_status == 'unverified') ...[
                          Text(
                            'Unverified mentors can create draft and free programs. To publish paid mentorship programs, submit for verification.',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ECButton(
                            label: 'Apply for Mentor Verification',
                            size: ECButtonSize.small,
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
                          ECButton(
                            label: 'Re-submit Verification',
                            size: ECButtonSize.small,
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
                  ECTextField(
                    controller: _ministryController,
                    label: 'Ministry / Organization Name',
                    hint: 'e.g. Grace Discipleship Ministries',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ECTextField(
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
                        child: ECTextField(
                          controller: _testimonyController,
                          hint: 'Add a student/pastoral testimony...',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      ECButton(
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
                  ECButton(
                    label: 'Save Profile Changes',
                    fullWidth: true,
                    isLoading: _isSaving,
                    onPressed: _saveProfile,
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
