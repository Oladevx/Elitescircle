class NotificationPreferenceItem {
  final String category; // 'transactional', 'announcements', 'community_activity', 'session_reminders', 'marketing'
  bool channelInApp;
  bool channelEmail;
  bool channelPush;
  bool channelSms;
  final bool isMandatory;

  NotificationPreferenceItem({
    required this.category,
    required this.channelInApp,
    required this.channelEmail,
    required this.channelPush,
    required this.channelSms,
    this.isMandatory = false,
  });

  factory NotificationPreferenceItem.fromJson(Map<String, dynamic> json) {
    final cat = json['category'] as String? ?? 'announcements';
    final isMandatory = cat == 'transactional' || ((json['is_mandatory'] ?? json['isMandatory'] ?? false) as bool);

    return NotificationPreferenceItem(
      category: cat,
      channelInApp: isMandatory ? true : ((json['channel_in_app'] ?? json['channelInApp'] ?? true) as bool),
      channelEmail: isMandatory ? true : ((json['channel_email'] ?? json['channelEmail'] ?? true) as bool),
      channelPush: (json['channel_push'] ?? json['channelPush'] ?? true) as bool,
      channelSms: (json['channel_sms'] ?? json['channelSms'] ?? false) as bool,
      isMandatory: isMandatory,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'channelInApp': channelInApp,
      'channelEmail': channelEmail,
      'channelPush': channelPush,
      'channelSms': channelSms,
    };
  }

  String get categoryTitle {
    switch (category) {
      case 'transactional':
        return 'Mandatory Transactional Receipts & Security';
      case 'announcements':
        return 'Cohort & Platform Announcements';
      case 'community_activity':
        return 'Discussions & Post Activity';
      case 'session_reminders':
        return 'Consultation & Live Session Reminders';
      case 'marketing':
        return 'Promotions & Course Bundles';
      default:
        return category.toUpperCase();
    }
  }
}
