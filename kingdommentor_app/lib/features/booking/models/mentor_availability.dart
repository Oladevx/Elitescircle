class MentorAvailability {
  final String id;
  final String mentorId;
  final int dayOfWeek;
  final String startTimeUtc;
  final String endTimeUtc;
  final int slotDurationMinutes;
  final int bufferMinutes;
  final double consultationFee;
  final bool isActive;

  MentorAvailability({
    required this.id,
    required this.mentorId,
    required this.dayOfWeek,
    required this.startTimeUtc,
    required this.endTimeUtc,
    required this.slotDurationMinutes,
    required this.bufferMinutes,
    required this.consultationFee,
    required this.isActive,
  });

  factory MentorAvailability.fromJson(Map<String, dynamic> json) {
    return MentorAvailability(
      id: json['id'] as String,
      mentorId: json['mentor_id'] as String,
      dayOfWeek: json['day_of_week'] as int? ?? 1,
      startTimeUtc: json['start_time_utc'] as String? ?? '09:00:00',
      endTimeUtc: json['end_time_utc'] as String? ?? '17:00:00',
      slotDurationMinutes: (json['slot_duration_minutes'] as num?)?.toInt() ?? 60,
      bufferMinutes: (json['buffer_minutes'] as num?)?.toInt() ?? 15,
      consultationFee: (json['consultation_fee'] as num?)?.toDouble() ?? 0.0,
      isActive: json['is_active'] as bool? ?? true,
    );
  }
}
