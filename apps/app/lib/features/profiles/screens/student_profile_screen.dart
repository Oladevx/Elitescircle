import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_avatar.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';
import 'package:elites_circle_app/state/auth/auth_providers.dart';

/// Student Profile Screen (Loop 7)
class StudentProfileScreen extends ConsumerStatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  ConsumerState<StudentProfileScreen> createState() =>
      _StudentProfileScreenState();
}

class _StudentProfileScreenState extends ConsumerState<StudentProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  String _selectedTimezone = 'UTC';
  bool _isSaving = false;

  static const _timezones = [
    'UTC',
    'Africa/Lagos',
    'Africa/Nairobi',
    'America/New_York',
    'America/Los_Angeles',
    'Europe/London',
  ];

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    _nameController.text =
        (user?.userMetadata?['display_name'] as String?) ??
            user?.email?.split('@')[0] ??
            '';
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    try {
      final row = await Supabase.instance.client
          .from('profiles')
          .select('*')
          .eq('id', user.id)
          .maybeSingle();
      if (row != null && mounted) {
        setState(() {
          final name = row['display_name'] ?? row['full_name'];
          if (name != null && '$name'.trim().isNotEmpty) {
            _nameController.text = '$name';
          }
          _bioController.text = '${row['bio'] ?? ''}';
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    setState(() => _isSaving = true);
    try {
      await Supabase.instance.client.from('profiles').upsert({
        'id': user.id,
        'user_id': user.id,
        'email': user.email ?? '',
        'full_name': _nameController.text.trim(),
        'display_name': _nameController.text.trim(),
        'bio': _bioController.text.trim(),
      });
      if (mounted) {
        ECSnackbar.show(
          context,
          message: 'Student profile updated successfully!',
          type: ECSnackbarType.success,
        );
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(
          context,
          message: 'Could not save profile: $e',
          type: ECSnackbarType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  ECAvatar(
                    name: _nameController.text.isNotEmpty
                        ? _nameController.text
                        : 'Student',
                    size: ECAvatarSize.xLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton.icon(
                    icon: const Icon(Icons.camera_alt_outlined, size: 18),
                    label: const Text('Change Avatar'),
                    onPressed: () {
                      ECSnackbar.show(context, message: 'Image picker trigger');
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ECTextField(
                    controller: _nameController,
                    label: 'Display Name',
                    hint: 'Your full name or display handle',
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'Display name is required'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ECTextField(
                    controller: _bioController,
                    label: 'Short Bio (Optional)',
                    hint: 'Share a brief intro for your cohort mates...',
                    maxLines: 3,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedTimezone,
                    decoration: const InputDecoration(
                      labelText: 'Timezone (Used for live session booking)',
                    ),
                    items: _timezones
                        .map((tz) => DropdownMenuItem(value: tz, child: Text(tz)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedTimezone = val);
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.security_rounded),
                      title: const Text('Privacy & Visibility'),
                      subtitle: Text(
                        'Your profile is visible only to cohort members sharing a program with you.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  ECButton(
                    label: 'Save Profile',
                    fullWidth: true,
                    isLoading: _isSaving,
                    onPressed: _save,
                  ),

                  // ── Become a Mentor section ──────────────────────
                  const SizedBox(height: AppSpacing.xl),
                  const Divider(),
                  const SizedBox(height: AppSpacing.md),
                  Text('Want to mentor others?',
                      style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Apply to become a verified mentor on ElitesCircle. '
                    'Your application will be reviewed by our admin team.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ECButton(
                    label: 'Apply to Become a Mentor',
                    variant: ECButtonVariant.secondary,
                    fullWidth: true,
                    onPressed: () => context.go(RouteNames.mentorApplication),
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
