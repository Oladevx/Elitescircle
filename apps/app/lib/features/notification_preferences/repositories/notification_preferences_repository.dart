import 'package:elites_circle_app/features/notification_preferences/models/notification_preference_item.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationPreferencesRepository {
  NotificationPreferencesRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<NotificationPreferenceItem>> fetchPreferences() async {
    final user = _client.auth.currentUser;
    final userId = user!.id;

    final response = await _client
        .from('notification_preferences')
        .select('*')
        .eq('user_id', userId);

    if ((response as List).isEmpty) {
      // No rows yet: create the standard preference set for this user
      await _saveDefaults(userId);
      final response2 = await _client
          .from('notification_preferences')
          .select('*')
          .eq('user_id', userId);
      return (response2 as List).map((json) => NotificationPreferenceItem.fromJson(json as Map<String, dynamic>)).toList();
    }
    return response.map((json) => NotificationPreferenceItem.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<void> savePreferences(List<NotificationPreferenceItem> items) async {
    final user = _client.auth.currentUser;
    final userId = user!.id;

    for (final item in items) {
      // Enforce mandatory transactional protection
      final isInApp = item.isMandatory ? true : item.channelInApp;
      final isEmail = item.isMandatory ? true : item.channelEmail;

      await _client.from('notification_preferences').upsert({
        'user_id': userId,
        'category': item.category,
        'channel_in_app': isInApp,
        'channel_email': isEmail,
        'channel_push': item.channelPush,
        'channel_sms': item.channelSms,
        'updated_at': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<void> _saveDefaults(String userId) async {
    const defaults = [
      ('transactional', true, true, true, false, true),
      ('announcements', true, true, true, false, false),
      ('community_activity', true, false, true, false, false),
      ('session_reminders', true, true, true, true, false),
      ('marketing', false, false, false, false, false),
    ];

    for (final d in defaults) {
      await _client.from('notification_preferences').upsert({
        'user_id': userId,
        'category': d.$1,
        'channel_in_app': d.$2,
        'channel_email': d.$3,
        'channel_push': d.$4,
        'channel_sms': d.$5,
        'is_mandatory': d.$6,
        'updated_at': DateTime.now().toIso8601String(),
      });
    }
  }
}
