class UserNotificationPreferences {
  final String id;
  final String userId;
  final bool pushEnabled;
  final bool emailEnabled;
  final bool smsEnabled;
  final bool notifyLiveSessions;
  final bool notifyAnnouncements;
  final bool notifyBookings;
  final bool notifyPrayerResponses;

  UserNotificationPreferences({
    required this.id,
    required this.userId,
    required this.pushEnabled,
    required this.emailEnabled,
    required this.smsEnabled,
    required this.notifyLiveSessions,
    required this.notifyAnnouncements,
    required this.notifyBookings,
    required this.notifyPrayerResponses,
  });

  factory UserNotificationPreferences.fromJson(Map<String, dynamic> json) {
    return UserNotificationPreferences(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      pushEnabled: json['push_enabled'] as bool? ?? true,
      emailEnabled: json['email_enabled'] as bool? ?? true,
      smsEnabled: json['sms_enabled'] as bool? ?? false,
      notifyLiveSessions: json['notify_live_sessions'] as bool? ?? true,
      notifyAnnouncements: json['notify_announcements'] as bool? ?? true,
      notifyBookings: json['notify_bookings'] as bool? ?? true,
      notifyPrayerResponses: json['notify_prayer_responses'] as bool? ?? true,
    );
  }
}
