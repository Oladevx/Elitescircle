import 'package:flutter_test/flutter_test.dart';
import 'package:kingdommentor_app/features/learning/models/curriculum_lesson.dart';
import 'package:kingdommentor_app/features/learning/models/curriculum_module.dart';

void main() {
  group('Phase 5 Learning Center Unit Tests', () {
    test('ContentType Enum Parsing', () {
      expect(ContentTypeExtension.fromDbString('video'), ContentType.video);
      expect(ContentTypeExtension.fromDbString('audio'), ContentType.audio);
      expect(ContentTypeExtension.fromDbString('pdf'), ContentType.pdf);
      expect(ContentTypeExtension.fromDbString('quiz'), ContentType.quiz);
      expect(ContentTypeExtension.fromDbString('assignment'), ContentType.assignment);
    });

    test('CurriculumModule & Lesson JSON parsing', () {
      final json = {
        'id': '55555555-5555-5555-5555-555555555555',
        'program_id': '22222222-2222-2222-2222-222222222222',
        'title': 'Module 1: Foundations of Intercession',
        'description': 'Understanding spiritual warfare and watching in the Spirit.',
        'order_index': 1,
        'curriculum_lessons': [
          {
            'id': '66666666-6666-6666-6666-666666666666',
            'module_id': '55555555-5555-5555-5555-555555555555',
            'program_id': '22222222-2222-2222-2222-222222222222',
            'title': 'Lesson 1.1: The Watchman Calling',
            'content_type': 'video',
            'r2_storage_key': 'courses/intercession/lesson1.mp4',
            'order_index': 1,
            'duration_seconds': 1800,
            'is_preview': true,
          }
        ],
      };

      final module = CurriculumModule.fromJson(json);
      expect(module.lessons.length, 1);
      expect(module.lessons.first.contentType, ContentType.video);
      expect(module.lessons.first.isPreview, true);
    });
  });
}
