import 'package:kingdommentor_app/features/learning/models/curriculum_lesson.dart';

class CurriculumModule {
  final String id;
  final String programId;
  final String title;
  final String? description;
  final int orderIndex;
  final List<CurriculumLesson> lessons;

  CurriculumModule({
    required this.id,
    required this.programId,
    required this.title,
    this.description,
    required this.orderIndex,
    required this.lessons,
  });

  factory CurriculumModule.fromJson(Map<String, dynamic> json) {
    final rawLessons = (json['curriculum_lessons'] as List<dynamic>?) ?? [];
    final lessonList = rawLessons.map((l) => CurriculumLesson.fromJson(l as Map<String, dynamic>)).toList();
    lessonList.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

    return CurriculumModule(
      id: json['id'] as String,
      programId: json['program_id'] as String,
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      orderIndex: (json['order_index'] as num?)?.toInt() ?? 0,
      lessons: lessonList,
    );
  }
}
