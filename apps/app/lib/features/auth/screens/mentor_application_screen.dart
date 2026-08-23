import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';
import 'package:elites_circle_app/state/auth/auth_providers.dart';

/// Mentor Application Screen — allows a student (or any user without the
/// mentor role) to submit their mentor verification application.
///
/// On submission, this calls the `submit_mentor_application` RPC which
/// creates/updates the `mentor_profiles` row and a
/// `mentor_verification_applications` row, both with status `pending`.
/// An admin must then review and approve before the user gains the mentor
/// role in the `profiles` table.
class MentorApplicationScreen extends ConsumerStatefulWidget {
  const MentorApplicationScreen({super.key});

  @override
  ConsumerState<MentorApplicationScreen> createState() =>
      _MentorApplicationScreenState();
}

class _MentorApplicationScreenState
    extends ConsumerState<MentorApplicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ministryController = TextEditingController();
  final _biographyController = TextEditingController();
  final _websiteController = TextEditingController();
  final _yearsController = TextEditingController();

  String _selectedTitle = 'ministry_leader';
  bool _statementAccepted = false;
  bool _isSubmitting = false;

  static const _titles = [
    ('pastor', 'Pastor'),
    ('apostle', 'Apostle'),
    ('prophet', 'Prophet'),
    ('evangelist', 'Evangelist'),
    ('teacher', 'Teacher'),
    ('ministry_leader', 'Ministry Leader'),
    ('entrepreneur', 'Entrepreneur'),
    ('coach', 'Coach'),
    ('author', 'Author'),
    ('worship_leader', 'Worship Leader'),
  ];

  @override
  void dispose() {
    _ministryController.dispose();
    _biographyController.dispose();
    _websiteController.dispose();
    _yearsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_statementAccepted) {
      ECSnackbar.show(context,
          message: 'Please accept the Statement of Faith to continue.',
          type: ECSnackbarType.error);
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final client = Supabase.instance.client;

      await client.rpc('submit_mentor_application', params: {
        'p_ministry_name': _ministryController.text.trim(),
        'p_primary_title': _selectedTitle,
        'p_biography': _biographyController.text.trim(),
        'p_years_in_ministry': int.tryParse(_yearsController.text.trim()) ?? 0,
        'p_social_links': <String, String>{},
        'p_id_document_url': '',
        'p_recommendation_letter_url': '',
        'p_ministry_website': _websiteController.text.trim(),
      });

      if (mounted) {
        // Navigate to the pending verification screen so the user sees
        // the "under review" status.
        context.go('/pending');
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(
          context,
          message: e
              .toString()
              .replaceFirst('Exception: ', 'Failed to submit application: '),
          type: ECSnackbarType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Apply to Become a Mentor'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.church_outlined,
                      size: 48,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Mentor Application',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Tell us about your ministry experience. An admin will '
                      'review your application before you can publish programs.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Ministry / Organization Name
                    ECTextField(
                      controller: _ministryController,
                      label: 'Ministry / Organization Name',
                      hint: 'e.g. Grace Life Ministries',
                      prefixIcon: const Icon(Icons.account_balance_outlined),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Ministry name is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Primary Title dropdown
                    DropdownButtonFormField<String>(
                      value: _selectedTitle,
                      decoration: const InputDecoration(
                        labelText: 'Primary Title / Role',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      items: _titles
                          .map((t) => DropdownMenuItem(
                                value: t.$1,
                                child: Text(t.$2),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedTitle = val);
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Biography
                    ECTextField(
                      controller: _biographyController,
                      label: 'Biography',
                      hint:
                          'Share your calling, ministry background, and what you hope to offer mentees\u2026',
                      maxLines: 4,
                      prefixIcon: const Icon(Icons.article_outlined),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'A brief biography is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Years in Ministry
                    ECTextField(
                      controller: _yearsController,
                      label: 'Years in Ministry / Leadership',
                      hint: 'e.g. 5',
                      keyboardType: TextInputType.number,
                      prefixIcon: const Icon(Icons.calendar_today_outlined),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Required';
                        }
                        if (int.tryParse(val.trim()) == null) {
                          return 'Enter a number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Website / Social
                    ECTextField(
                      controller: _websiteController,
                      label: 'Ministry Website or Social Media (Optional)',
                      hint: 'https://your-ministry.org',
                      keyboardType: TextInputType.url,
                      prefixIcon: const Icon(Icons.language_outlined),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Statement of Faith checkbox
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Statement of Faith',
                                style: theme.textTheme.titleSmall),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'I confirm that my teaching aligns with '
                              'orthodox Christian faith and I commit to '
                              'mentoring in a spirit of love, humility, and '
                              'biblical truth.',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              controlAffinity:
                                  ListTileControlAffinity.leading,
                              title: const Text(
                                  'I accept and affirm the above statement.'),
                              value: _statementAccepted,
                              onChanged: (val) {
                                setState(() =>
                                    _statementAccepted = val ?? false);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    ECButton(
                      label: 'Submit Application',
                      isLoading: _isSubmitting,
                      fullWidth: true,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ECButton(
                      label: 'Cancel',
                      variant: ECButtonVariant.ghost,
                      fullWidth: true,
                      onPressed: () => context.pop(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
