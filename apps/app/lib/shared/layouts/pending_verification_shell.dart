import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_button.dart';
import 'package:kingdom_mentor_app/state/auth/auth_providers.dart';

/// Full-screen view for mentor applicants awaiting admin approval.
class PendingVerificationShell extends ConsumerWidget {
  const PendingVerificationShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Application Status'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => ref.read(authStateNotifierProvider.notifier).signOut(),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppTheme.warningLight.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.hourglass_top_rounded,
                    size: 64,
                    color: AppTheme.warningLight,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Application Under Review',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Thank you for applying to serve as a Mentor on KingdomMentor.\n\nYour application (${user?.email}) has been received and is currently under review by our admin team.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Application Checklist', style: theme.textTheme.titleSmall),
                        const SizedBox(height: AppSpacing.sm),
                        const _ChecklistItem(title: 'Account Created & Verified', isDone: true),
                        const _ChecklistItem(title: 'Mentor Profile Submitted', isDone: true),
                        const _ChecklistItem(title: 'Admin Background Verification', isDone: false),
                        const _ChecklistItem(title: 'Mentor Portal Activation', isDone: false),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                KMButton(
                  label: 'Sign Out',
                  variant: KMButtonVariant.ghost,
                  onPressed: () => ref.read(authStateNotifierProvider.notifier).signOut(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChecklistItem extends StatelessWidget {
  const _ChecklistItem({
    required this.title,
    required this.isDone,
  });

  final String title;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            size: 18,
            color: isDone ? AppTheme.successLight : Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(title, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
