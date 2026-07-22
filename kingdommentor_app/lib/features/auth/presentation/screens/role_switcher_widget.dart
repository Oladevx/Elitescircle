import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdommentor_app/core/constants/enums.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/auth/models/user_profile.dart';
import 'package:kingdommentor_app/features/auth/providers/profile_provider.dart';

class RoleSwitcherWidget extends ConsumerWidget {
  final UserProfile profile;

  const RoleSwitcherWidget({super.key, required this.profile});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!profile.isMentor) return const SizedBox.shrink();

    final isMentorActive = profile.activeRole == UserRole.mentor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surfaceNavy,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primaryGold.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isMentorActive ? Icons.verified_user : Icons.school,
            size: 18,
            color: AppTheme.primaryGold,
          ),
          const SizedBox(width: 8),
          Text(
            isMentorActive ? 'Mentor Mode' : 'Student Mode',
            style: const TextStyle(
              color: AppTheme.textLight,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: isMentorActive,
            activeColor: AppTheme.primaryGold,
            onChanged: (val) async {
              final newRole = val ? UserRole.mentor : UserRole.student;
              final repo = ref.read(profileRepositoryProvider);
              try {
                await repo.switchActiveRole(newRole);
                ref.refresh(currentUserProfileProvider);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to switch role: $e')),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
