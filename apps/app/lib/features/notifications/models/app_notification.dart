import 'package:elites_circle_app/core/utils/safe_parse.dart';
class AppNotification {
  final String id;
  final String userId;
  final String type;
  final String title;
  final String body;
  final List<String> channels;
  final String deliveryStatus;
  final bool isRead;
  final Map<String, dynamic> data;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    required this.channels,
    required this.deliveryStatus,
    required this.isRead,
    required this.data,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      userId: (json['user_id'] ?? json['userId'] ?? '') as String,
      type: json['type'] as String? ?? 'GENERAL',
      title: json['title'] as String? ?? 'Notification',
      body: json['body'] as String? ?? '',
      channels: (json['channels'] as List? ?? ['in_app']).map((c) => c.toString()).toList(),
      deliveryStatus: (json['delivery_status'] ?? json['deliveryStatus'] ?? 'delivered') as String,
      isRead: (json['is_read'] ?? json['isRead'] ?? false) as bool,
      data: json['data'] as Map<String, dynamic>? ?? {},
      createdAt: json['created_at'] != null ? safeParseDateTime(json['created_at']) : DateTime.now(),
    );
  }
}
