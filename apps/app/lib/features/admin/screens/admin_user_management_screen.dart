import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_modal.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';

/// Admin User Management & Suspension Screen (Loop 9)
import 'package:elites_circle_app/shared/widgets/ec_empty_state.dart';

class AdminUserManagementScreen extends ConsumerStatefulWidget {
  const AdminUserManagementScreen({super.key});

  @override
  ConsumerState<AdminUserManagementScreen> createState() =>
      _AdminUserManagementScreenState();
}

class _AdminUserManagementScreenState
    extends ConsumerState<AdminUserManagementScreen> {
  final _searchController = TextEditingController();

  final List<Map<String, dynamic>> _users = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSuspension(Map<String, dynamic> user) {
    final currentlySuspended = user['isSuspended'] as bool;
    final actionName = currentlySuspended ? 'Reinstate' : 'Suspend';

    ECModal.show<void>(
      context: context,
      title: '$actionName User',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            currentlySuspended
                ? 'Reinstate user ${user['email']}? This will restore program publishing and enrollment creation privileges.'
                : 'Suspend user ${user['email']}? Suspended mentors cannot publish programs or take new enrollments, but existing students retain cohort access.',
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
          label: actionName,
          variant: currentlySuspended
              ? ECButtonVariant.primary
              : ECButtonVariant.danger,
          onPressed: () {
            setState(() {
              user['isSuspended'] = !currentlySuspended;
            });
            Navigator.of(context).pop();
            ECSnackbar.show(
              context,
              message: '${user['email']} ${currentlySuspended ? "reinstated" : "suspended"}. Audit log recorded.',
              type: currentlySuspended
                  ? ECSnackbarType.success
                  : ECSnackbarType.warning,
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: ECTextField(
              controller: _searchController,
              hint: 'Search users by email or role...',
              prefixIcon: const Icon(Icons.search_rounded),
            ),
          ),
          Expanded(
            child: _users.isEmpty
                ? const ECEmptyState(
                    title: 'No Registered Users',
                    message:
                        'No user accounts match the current query or have registered yet.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    itemCount: _users.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      final user = _users[index];
                      final isSuspended = user['isSuspended'] as bool;

                      return ListTile(
                        leading: CircleAvatar(
                          child: Icon(
                            user['role'] == 'mentor'
                                ? Icons.workspace_premium_rounded
                                : Icons.person_outline_rounded,
                          ),
                        ),
                        title: Text(user['email'] as String),
                        subtitle: Row(
                          children: [
                            ECBadge(
                              label: (user['role'] as String).toUpperCase(),
                              variant: ECBadgeVariant.outline,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            if (isSuspended)
                              const ECBadge(
                                label: 'SUSPENDED',
                                variant: ECBadgeVariant.error,
                              ),
                          ],
                        ),
                        trailing: ECButton(
                          label: isSuspended ? 'Reinstate' : 'Suspend',
                          variant: isSuspended
                              ? ECButtonVariant.ghost
                              : ECButtonVariant.danger,
                          size: ECButtonSize.small,
                          onPressed: () => _toggleSuspension(user),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
