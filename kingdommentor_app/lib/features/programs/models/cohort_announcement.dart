class CohortAnnouncement {
  final String id;
  final String programId;
  final String mentorId;
  final String title;
  final String content;
  final DateTime createdAt;

  CohortAnnouncement({
    required this.id,
    required this.programId,
    required this.mentorId,
    required this.title,
    required this.content,
    required this.createdAt,
  });

  factory CohortAnnouncement.fromJson(Map<String, dynamic> json) {
    return CohortAnnouncement(
      id: json['id'] as String,
      programId: json['program_id'] as String,
      mentorId: json['mentor_id'] as String,
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String? ?? DateTime.now().toIso8601String()),
    );
  }
}
