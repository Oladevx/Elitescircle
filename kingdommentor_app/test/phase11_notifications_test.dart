import 'package:flutter_test/flutter_test.dart';
import 'package:kingdommentor_app/features/notifications/models/app_notification.dart';
import 'package:kingdommentor_app/features/notifications/models/user_notification_preferences.dart';

void main() {
  group('Phase 11 Notifications Unit Tests', () {
    test('AppNotification JSON & Deep Link Parsing', () {
      final json = {
        'id': '60606060-6060-6060-6060-606060606060',
        'user_id': '11111111-1111-1111-1111-111111111111',
        'type': 'liveClassStarting',
        'title': 'Prophetic Masterclass Live Stream Started!',
        'body': 'Apostle Timothy has started the live video session. Click to join now.',
        'deep_link_route': '/live/99999999-9999-9999-9999-999999999999',
        'is_read': false,
        'created_at': '2026-01-01T00:00:00.000Z',
      };

      final notification = AppNotification.fromJson(json);
      expect(notification.type, AppNotificationType.liveClassStarting);
      expect(notification.deepLinkRoute, '/live/99999999-9999-9999-9999-999999999999');
      expect(notification.isRead, false);
    });

    test('UserNotificationPreferences JSON Parsing', () {
      final json = {
        'id': '70707070-7070-7070-7070-707070707070',
        'user_id': '11111111-1111-1111-1111-111111111111',
        'push_enabled': true,
        'email_enabled': true,
        'sms_enabled': false,
        'notify_live_sessions': true,
        'notify_announcements': true,
        'notify_bookings': true,
        'notify_prayer_responses': true,
      };

      final prefs = UserNotificationPreferences.fromJson(json);
      expect(prefs.pushEnabled, true);
      expect(prefs.smsEnabled, false);
    });
  });
}
