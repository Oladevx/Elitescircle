import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_empty_state.dart';
import 'package:elites_circle_app/shared/widgets/ec_modal.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';

/// Admin User Management — backed by Supabase `profiles`.
class AdminUserManagementScreen extends ConsumerStatefulWidget {
  const AdminUserManagementScreen({super.key});

  @override
  ConsumerState<AdminUserManagementScreen> createState() =>
      _AdminUserManagementScreenState();
}

class _AdminUserManagementScreenState
    extends ConsumerState<AdminUserManagementScreen> {
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _users = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      List rows;
      try {
        rows = await Supabase.instance.client
            .from('profiles')
            .select('*')
            .order('created_at', ascending: false)
            .limit(200) as List;
      } catch (_) {
        rows = await Supabase.instance.client
            .from('users')
            .select('*')
            .order('created_at', ascending: false)
            .limit(200) as List;
      }
      if (!mounted) return;
      setState(() {
        _users = rows.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  Future<void> _setSuspended(Map<String, dynamic> user, bool suspended) async {
    try {
      try {
        await Supabase.instance.client.from('profiles').update({
          'is_suspended': suspended,
        }).eq('id', '${user['id']}');
      } catch (_) {
        await Supabase.instance.client.from('users').update({
          'is_suspended': suspended,
        }).eq('id', '${user['id']}');
      }
      _load();
      if (mounted) {
        ECSnackbar.show(context,
            message: '${user['email']} ${suspended ? 'suspended' : 'reinstated'}.',
            type: suspended ? ECSnackbarType.warning : ECSnackbarType.success);
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context, message: 'Update failed: $e', type: ECSnackbarType.error);
      }
    }
  }

  void _toggleSuspension(Map<String, dynamic> user) {
    final currentlySuspended =
        (user['is_suspended'] ?? user['isSuspended'] ?? false) as bool;
    final actionName = currentlySuspended ? 'Reinstate' : 'Suspend';
    ECModal.show<void>(
      context: context,
      title: '$actionName User',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(currentlySuspended
              ? 'Reinstate user ${user['email']}? This will restore program publishing and enrollment creation privileges.'
              : 'Suspend user ${user['email']}? Suspended mentors cannot publish programs or take new enrollments, but existing students retain cohort access.'),
        ],
      ),
      actions: [
        ECButton(label: 'Cancel', variant: ECButtonVariant.ghost, onPressed: () => Navigator.of(context).pop()),
        ECButton(
          label: actionName,
          variant: currentlySuspended ? ECButtonVariant.primary : ECButtonVariant.danger,
          onPressed: () {
            Navigator.of(context).pop();
            _setSuspended(user, !currentlySuspended);
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchController.text.trim().toLowerCase();
    final filtered = q.isEmpty
        ? _users
        : _users.where((u) {
            final email = ((u['email'] ?? '') as String).toLowerCase();
            final role = ((u['role'] ?? u['role_primary'] ?? '') as String).toLowerCase();
            return email.contains(q) || role.contains(q);
          }).toList();

    Widget listBody;
    if (_isLoading) {
      listBody = const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      listBody = Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Error loading users: $_error'),
          const SizedBox(height: 12),
          ECButton(label: 'Retry', onPressed: _load),
        ]),
      );
    } else if (filtered.isEmpty) {
      listBody = const ECEmptyState(
        title: 'No Registered Users',
        message: 'No user accounts match the current query or have registered yet.',
      );
    } else {
      listBody = RefreshIndicator(
        onRefresh: _load,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          itemCount: filtered.length,
          separatorBuilder: (context, index) => const Divider(),
          itemBuilder: (context, index) {
            final user = filtered[index];
            final isSuspended = (user['is_suspended'] ?? user['isSuspended'] ?? false) as bool;
            final role = (user['role'] ?? user['role_primary'] ?? 'student') as String;
            return ListTile(
              leading: CircleAvatar(
                child: Icon(role == 'mentor' ? Icons.workspace_premium_rounded : Icons.person_outline_rounded),
              ),
              title: Text((user['email'] ?? '') as String),
              subtitle: Row(children: [
                ECBadge(label: role.toUpperCase(), variant: ECBadgeVariant.outline),
                const SizedBox(width: AppSpacing.xs),
                if (isSuspended) const ECBadge(label: 'SUSPENDED', variant: ECBadgeVariant.error),
              ]),
              trailing: ECButton(
                label: isSuspended ? 'Reinstate' : 'Suspend',
                variant: isSuspended ? ECButtonVariant.ghost : ECButtonVariant.danger,
                size: ECButtonSize.small,
                onPressed: () => _toggleSuspension(user),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
        actions: [IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _load)],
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
          Expanded(child: listBody),
        ],
      ),
    );
  }
}
