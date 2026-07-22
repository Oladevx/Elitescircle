enum AppNotificationType {
  liveClassStarting,
  cohortAnnouncement,
  bookingReminder,
  paymentReceipt,
  prayerResponse,
  certificateEarned,
  systemAlert
}

class AppNotification {
  final String id;
  final String userId;
  final AppNotificationType type;
  final String title;
  final String body;
  final String? deepLinkRoute;
  final bool isRead;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    this.deepLinkRoute,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      type: AppNotificationType.values.firstWhere(
        (e) => e.name == (json['type'] as String? ?? 'systemAlert'),
        orElse: () => AppNotificationType.systemAlert,
      ),
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      deepLinkRoute: json['deep_link_route'] as String?,
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String? ?? DateTime.now().toIso8601String()),
    );
  }
}
