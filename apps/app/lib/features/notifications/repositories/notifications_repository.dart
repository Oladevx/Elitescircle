import 'package:elites_circle_app/features/notifications/models/app_notification.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationsRepository {
  NotificationsRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<AppNotification>> fetchNotifications() async {
    final user = _client.auth.currentUser;
    final userId = user?.id ?? 'demo-user-id';

    try {
      final response = await _client
          .from('notifications')
          .select('*')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List).map((json) => AppNotification.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      return _getDemoNotifications(userId);
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _client.from('notifications').update({'is_read': true}).eq('id', notificationId);
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    final user = _client.auth.currentUser;
    final userId = user?.id ?? 'demo-user-id';

    try {
      await _client.from('notifications').update({'is_read': true}).eq('user_id', userId);
    } catch (_) {}
  }

  Future<void> registerFcmToken(String fcmToken) async {
    final user = _client.auth.currentUser;
    final userId = user?.id ?? 'demo-user-id';

    try {
      await _client.from('fcm_tokens').upsert({
        'user_id': userId,
        'fcm_token': fcmToken,
        'device_type': 'web',
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (_) {}
  }

  List<AppNotification> _getDemoNotifications(String userId) {
    return [
      AppNotification(
        id: 'notif-101',
        userId: userId,
        type: 'ENROLLMENT_COMPLETED',
        title: '🎉 Cohort Enrollment Confirmed',
        body: 'Welcome to the Christian Leadership Cohort. Your orientation session starts on Monday.',
        channels: ['in_app', 'email', 'fcm_push'],
        deliveryStatus: 'delivered',
        isRead: false,
        data: {'programId': 'prog-1'},
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      AppNotification(
        id: 'notif-102',
        userId: userId,
        type: 'BOOKING_CONFIRMED',
        title: '📅 1-on-1 Consultation Booked',
        body: 'Consultation session with Dr. Sarah Vance confirmed for Thursday at 10:00 AM.',
        channels: ['in_app', 'email'],
        deliveryStatus: 'delivered',
        isRead: true,
        data: {'bookingId': 'b-101'},
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      AppNotification(
        id: 'notif-103',
        userId: userId,
        type: 'SUBMISSION_GRADED',
        title: '📝 Homework Graded',
        body: 'Your week #2 strategy submission has been graded with feedback.',
        channels: ['in_app', 'email'],
        deliveryStatus: 'delivered',
        isRead: false,
        data: {'submissionId': 'sub-2'},
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
    ];
  }
}
