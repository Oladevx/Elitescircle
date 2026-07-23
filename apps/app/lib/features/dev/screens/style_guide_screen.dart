import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_avatar.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_badge.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_card.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_chip.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_divider.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_empty_state.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_loading_state.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_modal.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_snackbar.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_text_field.dart';

/// Dev-only style guide screen rendering every design system component primitive.
class StyleGuideScreen extends StatefulWidget {
  const StyleGuideScreen({super.key});

  @override
  State<StyleGuideScreen> createState() => _StyleGuideScreenState();
}

class _StyleGuideScreenState extends State<StyleGuideScreen> {
  bool _chipSelected = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('KingdomMentor Design System'),
        actions: [
          IconButton(
            icon: Icon(
              theme.brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: () {
              KMSnackbar.show(
                context,
                message: 'Theme is controlled by system theme',
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Color Palette & Tokens',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _ColorBox('Primary', theme.colorScheme.primary, theme.colorScheme.onPrimary),
                _ColorBox('Secondary', theme.colorScheme.secondary, theme.colorScheme.onSecondary),
                _ColorBox('Surface', theme.colorScheme.surface, theme.colorScheme.onSurface),
                _ColorBox('Error', theme.colorScheme.error, theme.colorScheme.onError),
                const _ColorBox('Success', AppTheme.successLight, Colors.white),
                const _ColorBox('Warning', AppTheme.warningLight, Colors.black),
              ],
            ),
            const KMDivider(label: 'Buttons'),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                KMButton(
                  label: 'Primary Button',
                  onPressed: () {},
                ),
                KMButton(
                  label: 'Secondary',
                  variant: KMButtonVariant.secondary,
                  onPressed: () {},
                ),
                KMButton(
                  label: 'Ghost',
                  variant: KMButtonVariant.ghost,
                  onPressed: () {},
                ),
                KMButton(
                  label: 'Danger',
                  variant: KMButtonVariant.danger,
                  onPressed: () {},
                ),
                KMButton(
                  label: 'Loading',
                  isLoading: true,
                  onPressed: () {},
                ),
                KMButton(
                  label: 'With Icon',
                  icon: Icons.add_rounded,
                  onPressed: () {},
                ),
              ],
            ),
            const KMDivider(label: 'Form Inputs'),
            const SizedBox(height: AppSpacing.md),
            const KMTextField(
              label: 'Email Address',
              hint: 'enter your email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            const SizedBox(height: AppSpacing.sm),
            const KMTextField(
              label: 'Password',
              hint: 'enter password',
              obscureText: true,
              prefixIcon: Icon(Icons.lock_outline),
            ),
            const SizedBox(height: AppSpacing.sm),
            const KMTextField(
              label: 'Error State',
              hint: 'invalid input',
              errorText: 'This field is required',
            ),
            const KMDivider(label: 'Avatars & Badges'),
            const SizedBox(height: AppSpacing.md),
            const Row(
              children: [
                KMAvatar(name: 'John Doe', size: KMAvatarSize.small),
                SizedBox(width: AppSpacing.sm),
                KMAvatar(name: 'Mary Jane', isOnline: true),
                SizedBox(width: AppSpacing.sm),
                KMAvatar(name: 'Kingdom Mentor', size: KMAvatarSize.large, showBadge: true),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            const Wrap(
              spacing: AppSpacing.sm,
              children: [
                KMBadge(label: 'Active', variant: KMBadgeVariant.success),
                KMBadge(label: 'Pending', variant: KMBadgeVariant.warning),
                KMBadge(label: 'Failed', variant: KMBadgeVariant.error),
                KMBadge(label: 'Mentor'),
                KMBadge(label: 'Outline', variant: KMBadgeVariant.outline),
              ],
            ),
            const KMDivider(label: 'Chips & Cards'),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                KMChip(
                  label: 'Selectable Chip',
                  isSelected: _chipSelected,
                  onSelected: (val) => setState(() => _chipSelected = val),
                ),
                KMChip(
                  label: 'Discipleship',
                  isSelected: true,
                  onSelected: (v) {},
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            KMCard(
              title: 'Kingdom Mentorship Cohort',
              subtitle: '12-week intensive mentorship program',
              action: KMButton(
                label: 'View',
                size: KMButtonSize.small,
                onPressed: () {},
              ),
              child: const Text('Enrolled Students: 24 / 30 max capacity'),
            ),
            const KMDivider(label: 'Modals & Toasts'),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                KMButton(
                  label: 'Show Modal',
                  onPressed: () {
                    KMModal.show<void>(
                      context: context,
                      title: 'Sample Modal',
                      child: const Text('This is a responsive modal dialog / bottom sheet.'),
                      actions: [
                        KMButton(
                          label: 'Close',
                          variant: KMButtonVariant.ghost,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        KMButton(
                          label: 'Confirm',
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    );
                  },
                ),
                KMButton(
                  label: 'Show Toast',
                  variant: KMButtonVariant.secondary,
                  onPressed: () {
                    KMSnackbar.show(
                      context,
                      message: 'Operation completed successfully!',
                      type: KMSnackbarType.success,
                    );
                  },
                ),
              ],
            ),
            const KMDivider(label: 'Empty & Loading States'),
            const SizedBox(height: AppSpacing.md),
            const KMEmptyState(
              title: 'No Enrollments Yet',
              message: 'You have not joined any mentorship program.',
              actionLabel: 'Explore Programs',
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Loading Skeleton Primitive:', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            const KMLoadingState(itemCount: 2),
          ],
        ),
      ),
    );
  }
}

class _ColorBox extends StatelessWidget {
  const _ColorBox(this.name, this.bg, this.fg);

  final String name;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 60,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusSM),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      alignment: Alignment.center,
      child: Text(
        name,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
