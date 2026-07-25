import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_avatar.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_badge.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_card.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_chip.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_divider.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_empty_state.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_loading_state.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_modal.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_snackbar.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_text_field.dart';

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
        title: const Text('ElitesCircle Design System'),
        actions: [
          IconButton(
            icon: Icon(
              theme.brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: () {
              ECSnackbar.show(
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
            const ECDivider(label: 'Buttons'),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                ECButton(
                  label: 'Primary Button',
                  onPressed: () {},
                ),
                ECButton(
                  label: 'Secondary',
                  variant: ECButtonVariant.secondary,
                  onPressed: () {},
                ),
                ECButton(
                  label: 'Ghost',
                  variant: ECButtonVariant.ghost,
                  onPressed: () {},
                ),
                ECButton(
                  label: 'Danger',
                  variant: ECButtonVariant.danger,
                  onPressed: () {},
                ),
                ECButton(
                  label: 'Loading',
                  isLoading: true,
                  onPressed: () {},
                ),
                ECButton(
                  label: 'With Icon',
                  icon: Icons.add_rounded,
                  onPressed: () {},
                ),
              ],
            ),
            const ECDivider(label: 'Form Inputs'),
            const SizedBox(height: AppSpacing.md),
            const ECTextField(
              label: 'Email Address',
              hint: 'enter your email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            const SizedBox(height: AppSpacing.sm),
            const ECTextField(
              label: 'Password',
              hint: 'enter password',
              obscureText: true,
              prefixIcon: Icon(Icons.lock_outline),
            ),
            const SizedBox(height: AppSpacing.sm),
            const ECTextField(
              label: 'Error State',
              hint: 'invalid input',
              errorText: 'This field is required',
            ),
            const ECDivider(label: 'Avatars & Badges'),
            const SizedBox(height: AppSpacing.md),
            const Row(
              children: [
                ECAvatar(name: 'John Doe', size: ECAvatarSize.small),
                SizedBox(width: AppSpacing.sm),
                ECAvatar(name: 'Mary Jane', isOnline: true),
                SizedBox(width: AppSpacing.sm),
                ECAvatar(name: 'Elites Circle', size: ECAvatarSize.large, showBadge: true),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            const Wrap(
              spacing: AppSpacing.sm,
              children: [
                ECBadge(label: 'Active', variant: ECBadgeVariant.success),
                ECBadge(label: 'Pending', variant: ECBadgeVariant.warning),
                ECBadge(label: 'Failed', variant: ECBadgeVariant.error),
                ECBadge(label: 'Mentor'),
                ECBadge(label: 'Outline', variant: ECBadgeVariant.outline),
              ],
            ),
            const ECDivider(label: 'Chips & Cards'),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                ECChip(
                  label: 'Selectable Chip',
                  isSelected: _chipSelected,
                  onSelected: (val) => setState(() => _chipSelected = val),
                ),
                ECChip(
                  label: 'Discipleship',
                  isSelected: true,
                  onSelected: (v) {},
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ECCard(
              title: 'Elites Circleship Cohort',
              subtitle: '12-week intensive mentorship program',
              action: ECButton(
                label: 'View',
                size: ECButtonSize.small,
                onPressed: () {},
              ),
              child: const Text('Enrolled Students: 24 / 30 max capacity'),
            ),
            const ECDivider(label: 'Modals & Toasts'),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                ECButton(
                  label: 'Show Modal',
                  onPressed: () {
                    ECModal.show<void>(
                      context: context,
                      title: 'Sample Modal',
                      child: const Text('This is a responsive modal dialog / bottom sheet.'),
                      actions: [
                        ECButton(
                          label: 'Close',
                          variant: ECButtonVariant.ghost,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        ECButton(
                          label: 'Confirm',
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    );
                  },
                ),
                ECButton(
                  label: 'Show Toast',
                  variant: ECButtonVariant.secondary,
                  onPressed: () {
                    ECSnackbar.show(
                      context,
                      message: 'Operation completed successfully!',
                      type: ECSnackbarType.success,
                    );
                  },
                ),
              ],
            ),
            const ECDivider(label: 'Empty & Loading States'),
            const SizedBox(height: AppSpacing.md),
            const ECEmptyState(
              title: 'No Enrollments Yet',
              message: 'You have not joined any mentorship program.',
              actionLabel: 'Explore Programs',
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Loading Skeleton Primitive:', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            const ECLoadingState(itemCount: 2),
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
