import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kingdommentor_app/features/notifications/models/app_notification.dart';
import 'package:kingdommentor_app/features/notifications/models/user_notification_preferences.dart';

class NotificationRepository {
  final SupabaseClient _supabase;

  NotificationRepository(this._supabase);

  // Stream User In-App Notifications
  Stream<List<AppNotification>> streamUserNotifications(String userId) {
    return _supabase
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .map((data) => data.map((e) => AppNotification.fromJson(e)).toList());
  }

  // Mark All Notifications Read (RPC)
  Future<void> markAllAsRead() async {
    await _supabase.rpc('mark_notifications_read');
  }

  // Fetch Notification Preferences
  Future<UserNotificationPreferences?> fetchPreferences(String userId) async {
    final response = await _supabase
        .from('user_notification_preferences')
        .select()
        .eq('user_id', userId)
        .maybeSingle();

    if (response == null) return null;
    return UserNotificationPreferences.fromJson(response as Map<String, dynamic>);
  }

  // Save Notification Preferences
  Future<void> savePreferences({
    required String userId,
    required bool pushEnabled,
    required bool emailEnabled,
    required bool smsEnabled,
  }) async {
    await _supabase.from('user_notification_preferences').upsert({
      'user_id': userId,
      'push_enabled': pushEnabled,
      'email_enabled': emailEnabled,
      'sms_enabled': smsEnabled,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }
}
