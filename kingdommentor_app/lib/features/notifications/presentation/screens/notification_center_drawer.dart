import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/notifications/providers/notification_provider.dart';
import 'package:go_router/go_router.dart';

class NotificationCenterDrawer extends ConsumerWidget {
  const NotificationCenterDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(userNotificationsStreamProvider);

    return Drawer(
      backgroundColor: AppTheme.cardNavy,
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: AppTheme.surfaceNavy),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.notifications_active, color: AppTheme.primaryGold, size: 28),
                    const SizedBox(width: 12),
                    Text('Notifications', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
                TextButton(
                  onPressed: () async {
                    final repo = ref.read(notificationRepositoryProvider);
                    await repo.markAllAsRead();
                  },
                  child: const Text('Mark Read', style: TextStyle(color: AppTheme.primaryGold, fontSize: 12)),
                ),
              ],
            ),
          ),
          Expanded(
            child: notificationsAsync.when(
              data: (list) {
                if (list.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('You have no notifications yet.', style: TextStyle(color: AppTheme.textMuted)),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final item = list[index];
                    return ListTile(
                      tileColor: item.isRead ? Colors.transparent : AppTheme.surfaceNavy.withOpacity(0.5),
                      leading: CircleAvatar(
                        backgroundColor: item.isRead ? AppTheme.cardNavy : AppTheme.primaryGold,
                        child: Icon(Icons.notifications, color: item.isRead ? AppTheme.textMuted : Colors.black, size: 20),
                      ),
                      title: Text(item.title, style: TextStyle(fontWeight: item.isRead ? FontWeight.normal : FontWeight.bold, fontSize: 14)),
                      subtitle: Text(item.body, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                      trailing: Text(item.createdAt.toIso8601String().split('T')[0], style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
                      onTap: () {
                        if (item.deepLinkRoute != null) {
                          Navigator.pop(context);
                          context.go(item.deepLinkRoute!);
                        }
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.tune, color: AppTheme.primaryGold),
            title: const Text('Notification Preferences'),
            onTap: () {
              Navigator.pop(context);
              context.go('/notifications/preferences');
            },
          ),
        ],
      ),
    );
  }
}
