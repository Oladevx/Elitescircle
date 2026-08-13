import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/notifications/models/app_notification.dart';
import 'package:elites_circle_app/features/notifications/repositories/notifications_repository.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';

final userNotificationsProvider =
    FutureProvider<List<AppNotification>>((ref) async {
  final repo = NotificationsRepository();
  return repo.fetchNotifications();
});

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  Future<void> _markAsRead(AppNotification notification) async {
    if (notification.isRead) return;

    final repo = NotificationsRepository();
    await repo.markAsRead(notification.id);
    ref.invalidate(userNotificationsProvider);
  }

  Future<void> _markAllAsRead() async {
    final repo = NotificationsRepository();
    await repo.markAllAsRead();
    ref.invalidate(userNotificationsProvider);
    if (mounted) {
      ECSnackbar.show(context, message: 'All notifications marked as read.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final notificationsAsync = ref.watch(userNotificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Center'),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all_rounded),
            tooltip: 'Mark All as Read',
            onPressed: _markAllAsRead,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(userNotificationsProvider),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.notifications_active_rounded,
                    size: 28, color: Colors.purple),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Multi-Channel Notifications',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Consumes domain events emitted across Loops 6–33. Routed via In-App, FCM Push, and Email channels.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),
            notificationsAsync.when(
              data: (notifications) {
                if (notifications.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Text('No notifications received.'),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: notifications.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final n = notifications[index];
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        side: BorderSide(
                          color: n.isRead
                              ? Theme.of(context)
                                  .colorScheme
                                  .outlineVariant
                                  .withValues(alpha: 0.3)
                              : Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: 0.5),
                          width: n.isRead ? 1 : 1.5,
                        ),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: n.isRead
                              ? Colors.grey.shade200
                              : Colors.purple.shade100,
                          child: Icon(
                            n.isRead
                                ? Icons.notifications_none_rounded
                                : Icons.notifications_active_rounded,
                            color: n.isRead ? Colors.grey : Colors.purple,
                          ),
                        ),
                        title: Text(
                          n.title,
                          style: TextStyle(
                            fontWeight:
                                n.isRead ? FontWeight.normal : FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(n.body),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              children: n.channels.map((ch) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.purple.shade50,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                        color: Colors.purple.shade200),
                                  ),
                                  child: Text(
                                    ch.toUpperCase(),
                                    style: const TextStyle(
                                        fontSize: 9,
                                        color: Colors.purple,
                                        fontWeight: FontWeight.bold),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                        trailing: n.isRead
                            ? null
                            : IconButton(
                                icon: const Icon(
                                    Icons.check_circle_outline_rounded,
                                    color: Colors.purple),
                                tooltip: 'Mark as read',
                                onPressed: () => _markAsRead(n),
                              ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Error loading notifications: $err'),
            ),
          ],
        ),
      ),
    );
  }
}
