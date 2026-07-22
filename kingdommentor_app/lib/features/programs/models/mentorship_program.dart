enum ProgramType { free, paidOneTime, paidMonthly }

extension ProgramTypeExtension on ProgramType {
  String toDbString() {
    switch (this) {
      case ProgramType.free:
        return 'free';
      case ProgramType.paidOneTime:
        return 'paid_one_time';
      case ProgramType.paidMonthly:
        return 'paid_monthly';
    }
  }

  static ProgramType fromDbString(String str) {
    switch (str.toLowerCase()) {
      case 'paid_one_time':
        return ProgramType.paidOneTime;
      case 'paid_monthly':
        return ProgramType.paidMonthly;
      case 'free':
      default:
        return ProgramType.free;
    }
  }

  String get displayName {
    switch (this) {
      case ProgramType.free:
        return 'Free Discipleship';
      case ProgramType.paidOneTime:
        return 'Paid (One-Time)';
      case ProgramType.paidMonthly:
        return 'Paid (Monthly)';
    }
  }
}

enum ProgramStatus { draft, published, full, closed, archived }

extension ProgramStatusExtension on ProgramStatus {
  String toDbString() => name;

  static ProgramStatus fromDbString(String str) {
    return ProgramStatus.values.firstWhere(
      (e) => e.name == str,
      orElse: () => ProgramStatus.draft,
    );
  }

  String get displayName {
    switch (this) {
      case ProgramStatus.draft:
        return 'Draft';
      case ProgramStatus.published:
        return 'Open for Enrollment';
      case ProgramStatus.full:
        return 'Cohort Full';
      case ProgramStatus.closed:
        return 'Enrollment Closed';
      case ProgramStatus.archived:
        return 'Archived';
    }
  }
}

class MentorshipProgram {
  final String id;
  final String mentorId;
  final String title;
  final String description;
  final ProgramType programType;
  final double price;
  final String currency;
  final int maxStudents;
  final int enrolledCount;
  final int durationWeeks;
  final Map<String, dynamic> weeklySchedule;
  final ProgramStatus status;
  final String? bannerImageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? mentorName;

  MentorshipProgram({
    required this.id,
    required this.mentorId,
    required this.title,
    required this.description,
    required this.programType,
    required this.price,
    required this.currency,
    required this.maxStudents,
    required this.enrolledCount,
    required this.durationWeeks,
    required this.weeklySchedule,
    required this.status,
    this.bannerImageUrl,
    required this.createdAt,
    required this.updatedAt,
    this.mentorName,
  });

  factory MentorshipProgram.fromJson(Map<String, dynamic> json) {
    return MentorshipProgram(
      id: json['id'] as String,
      mentorId: json['mentor_id'] as String,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      programType: ProgramTypeExtension.fromDbString(json['program_type'] as String? ?? 'free'),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'USD',
      maxStudents: (json['max_students'] as num?)?.toInt() ?? 0,
      enrolledCount: (json['enrolled_count'] as num?)?.toInt() ?? 0,
      durationWeeks: (json['duration_weeks'] as num?)?.toInt() ?? 4,
      weeklySchedule: (json['weekly_schedule'] as Map<String, dynamic>?) ?? {},
      status: ProgramStatusExtension.fromDbString(json['status'] as String? ?? 'draft'),
      bannerImageUrl: json['banner_image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String? ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] as String? ?? DateTime.now().toIso8601String()),
      mentorName: json['mentor_profiles'] != null ? json['mentor_profiles']['ministry_name'] as String? : null,
    );
  }

  bool get isFull => maxStudents > 0 && enrolledCount >= maxStudents;
  bool get isUnlimited => maxStudents == 0;
}
