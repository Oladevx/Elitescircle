import 'package:elites_circle_app/features/notification_preferences/models/notification_preference_item.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationPreferencesRepository {
  NotificationPreferencesRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<NotificationPreferenceItem>> fetchPreferences() async {
    final user = _client.auth.currentUser;
    final userId = user?.id ?? 'demo-user-id';

    try {
      final response = await _client
          .from('notification_preferences')
          .select('*')
          .eq('user_id', userId);

      if ((response as List).isEmpty) return _getDefaults();
      return (response as List).map((json) => NotificationPreferenceItem.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      return _getDefaults();
    }
  }

  Future<void> savePreferences(List<NotificationPreferenceItem> items) async {
    final user = _client.auth.currentUser;
    final userId = user?.id ?? 'demo-user-id';

    try {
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
    } catch (_) {}
  }

  List<NotificationPreferenceItem> _getDefaults() {
    return [
      NotificationPreferenceItem(
        category: 'transactional',
        channelInApp: true,
        channelEmail: true,
        channelPush: true,
        channelSms: false,
        isMandatory: true,
      ),
      NotificationPreferenceItem(
        category: 'announcements',
        channelInApp: true,
        channelEmail: true,
        channelPush: true,
        channelSms: false,
      ),
      NotificationPreferenceItem(
        category: 'community_activity',
        channelInApp: true,
        channelEmail: false,
        channelPush: true,
        channelSms: false,
      ),
      NotificationPreferenceItem(
        category: 'session_reminders',
        channelInApp: true,
        channelEmail: true,
        channelPush: true,
        channelSms: true,
      ),
      NotificationPreferenceItem(
        category: 'marketing',
        channelInApp: false,
        channelEmail: false,
        channelPush: false,
        channelSms: false,
      ),
    ];
  }
}
