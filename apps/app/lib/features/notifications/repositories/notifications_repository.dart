import 'package:elites_circle_app/features/notifications/models/app_notification.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationsRepository {
  NotificationsRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<AppNotification>> fetchNotifications() async {
    final user = _client.auth.currentUser;
    final userId = user!.id;

    try {
      final response = await _client
          .from('notifications')
          .select('*')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List).map((json) => AppNotification.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> markAsRead(String notificationId) async {
    await _client.from('notifications').update({'is_read': true}).eq('id', notificationId);
  }

  Future<void> markAllAsRead() async {
    final user = _client.auth.currentUser;
    final userId = user!.id;

    await _client.from('notifications').update({'is_read': true}).eq('user_id', userId);
  }

  Future<void> registerFcmToken(String fcmToken) async {
    final user = _client.auth.currentUser;
    final userId = user!.id;

    await _client.from('fcm_tokens').upsert({
      'user_id': userId,
      'fcm_token': fcmToken,
      'device_type': kIsWeb
          ? 'web'
          : defaultTargetPlatform == TargetPlatform.android
              ? 'android'
              : 'ios',
      'updated_at': DateTime.now().toIso8601String(),
    });
  }
}
