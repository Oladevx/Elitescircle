enum ContentType { video, audio, pdf, slides, quiz, assignment }

extension ContentTypeExtension on ContentType {
  String toDbString() => name;

  static ContentType fromDbString(String str) {
    return ContentType.values.firstWhere(
      (e) => e.name == str,
      orElse: () => ContentType.video,
    );
  }

  String get displayName {
    switch (this) {
      case ContentType.video:
        return 'Video Lecture';
      case ContentType.audio:
        return 'Audio Teaching';
      case ContentType.pdf:
        return 'PDF Guide';
      case ContentType.slides:
        return 'Slide Deck';
      case ContentType.quiz:
        return 'Quiz Assessment';
      case ContentType.assignment:
        return 'Practical Assignment';
    }
  }
}

class CurriculumLesson {
  final String id;
  final String moduleId;
  final String programId;
  final String title;
  final ContentType contentType;
  final String? r2StorageKey;
  final String? bodyText;
  final int orderIndex;
  final int durationSeconds;
  final bool isPreview;

  CurriculumLesson({
    required this.id,
    required this.moduleId,
    required this.programId,
    required this.title,
    required this.contentType,
    this.r2StorageKey,
    this.bodyText,
    required this.orderIndex,
    required this.durationSeconds,
    required this.isPreview,
  });

  factory CurriculumLesson.fromJson(Map<String, dynamic> json) {
    return CurriculumLesson(
      id: json['id'] as String,
      moduleId: json['module_id'] as String,
      programId: json['program_id'] as String,
      title: json['title'] as String? ?? '',
      contentType: ContentTypeExtension.fromDbString(json['content_type'] as String? ?? 'video'),
      r2StorageKey: json['r2_storage_key'] as String?,
      bodyText: json['body_text'] as String?,
      orderIndex: (json['order_index'] as num?)?.toInt() ?? 0,
      durationSeconds: (json['duration_seconds'] as num?)?.toInt() ?? 0,
      isPreview: json['is_preview'] as bool? ?? false,
    );
  }
}
