import 'package:elites_circle_app/features/ai_study_companion/models/study_materials.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AiStudyRepository {
  AiStudyRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<StudyMaterials> fetchStudyMaterials(String lessonId) async {
    try {
      final response = await _client
          .from('lesson_study_materials')
          .select('*')
          .eq('lesson_id', lessonId)
          .maybeSingle();

      if (response == null) return _getDemoMaterials(lessonId);
      return StudyMaterials.fromJson(response);
    } catch (_) {
      return _getDemoMaterials(lessonId);
    }
  }

  StudyMaterials _getDemoMaterials(String lessonId) {
    return StudyMaterials(
      id: 'mat-101',
      lessonId: lessonId,
      mentorId: 'mentor-1',
      summaryText:
        'Key Takeaways:\n• Christian leadership prioritizes servant hearts over hierarchical authority.\n• Stewardship requires financial transparency and ethical capital allocation.\n• Integrity is the cornerstone of faithful ministry in the workplace.',
      flashcards: [
        FlashcardItem(
          id: 'fc-1',
          front: 'What is the primary foundation of Christian leadership?',
          back: 'Servant leadership, humility, and biblical stewardship.',
        ),
        FlashcardItem(
          id: 'fc-2',
          front: 'How is financial stewardship defined in this curriculum?',
          back: '10% tithing, transparent reporting, and investing in sustainable ministry.',
        ),
        FlashcardItem(
          id: 'fc-3',
          front: 'What distinguishes Christian leadership from secular management?',
          back: 'Focus on eternal impact, spiritual alignment, and servant hearts.',
        ),
      ],
      quizQuestions: [
        QuizQuestionItem(
          id: 'qq-1',
          question: 'Which principle is essential for faithful financial stewardship?',
          options: ['Maximizing short-term profit', '10% tithing & transparent reporting', 'Speculative trading', 'Unregulated debt'],
          correctIndex: 1,
          explanation: 'Lesson 1.2 emphasizes 10% tithing and transparent financial reporting as core stewardship pillars.',
        ),
        QuizQuestionItem(
          id: 'qq-2',
          question: 'What is the core measure of success in Christian leadership?',
          options: ['Corporate title', 'Spiritual alignment & servant leadership', 'Net worth', 'Follower count'],
          correctIndex: 1,
          explanation: 'Servant leadership and spiritual alignment are the primary measures of Christian leadership success.',
        ),
      ],
    );
  }
}
