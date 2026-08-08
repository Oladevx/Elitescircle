class AvailabilitySlot {
  final String id;
  final String mentorId;
  final int dayOfWeek; // 0=Sun, 1=Mon...
  final String startTime; // '10:00'
  final String endTime; // '11:00'
  final String timezone; // 'UTC' or 'America/New_York'
  final int slotDurationMinutes;
  final bool isActive;

  AvailabilitySlot({
    required this.id,
    required this.mentorId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.timezone,
    this.slotDurationMinutes = 60,
    this.isActive = true,
  });

  factory AvailabilitySlot.fromJson(Map<String, dynamic> json) {
    return AvailabilitySlot(
      id: json['id'] as String,
      mentorId: (json['mentor_id'] ?? json['mentorId'] ?? '') as String,
      dayOfWeek: (json['day_of_week'] ?? json['dayOfWeek'] ?? 1) as int,
      startTime: (json['start_time'] ?? json['startTime'] ?? '10:00') as String,
      endTime: (json['end_time'] ?? json['endTime'] ?? '11:00') as String,
      timezone: json['timezone'] as String? ?? 'UTC',
      slotDurationMinutes: (json['slot_duration_minutes'] ?? json['slotDurationMinutes'] ?? 60) as int,
      isActive: (json['is_active'] ?? json['isActive'] ?? true) as bool,
    );
  }

  String get dayName {
    const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return (dayOfWeek >= 0 && dayOfWeek < 7) ? days[dayOfWeek] : 'Day';
  }
}
