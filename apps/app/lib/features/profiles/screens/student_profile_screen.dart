import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_avatar.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_snackbar.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_text_field.dart';
import 'package:kingdom_mentor_app/state/auth/auth_providers.dart';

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
    _nameController.text = user?.email?.split('@')[0] ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      KMSnackbar.show(
        context,
        message: 'Student profile updated successfully!',
        type: KMSnackbarType.success,
      );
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
                  KMAvatar(
                    name: _nameController.text.isNotEmpty
                        ? _nameController.text
                        : 'Student',
                    size: KMAvatarSize.xLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton.icon(
                    icon: const Icon(Icons.camera_alt_outlined, size: 18),
                    label: const Text('Change Avatar'),
                    onPressed: () {
                      KMSnackbar.show(context, message: 'Image picker trigger');
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  KMTextField(
                    controller: _nameController,
                    label: 'Display Name',
                    hint: 'Your full name or display handle',
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'Display name is required'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  KMTextField(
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
                  KMButton(
                    label: 'Save Profile',
                    fullWidth: true,
                    onPressed: _save,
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
