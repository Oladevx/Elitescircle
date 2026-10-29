import 'package:elites_circle_app/features/study_materials/models/study_materials.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StudyMaterialsRepository {
  StudyMaterialsRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<StudyMaterials> fetchStudyMaterials(String lessonId) async {
    try {
      final response = await _client
          .from('lesson_study_materials')
          .select('*')
          .eq('lesson_id', lessonId)
          .maybeSingle();

      if (response != null) {
        return StudyMaterials.fromJson(response);
      }
    } catch (_) {}

    String programTitle = 'Kingdom Leadership & Spiritual Discipleship';
    String programDesc =
        'Walk in scriptural authority, disciplined prayer, and Christ-centered servant leadership.';
    String mentorId = 'mentor';

    try {
      final prog = await _client
          .from('programs')
          .select('id, title, description, mentor_id')
          .eq('id', lessonId)
          .maybeSingle();
      if (prog != null) {
        programTitle = (prog['title'] as String?) ?? programTitle;
        programDesc = (prog['description'] as String?) ?? programDesc;
        mentorId = (prog['mentor_id'] as String?) ?? mentorId;
      }
    } catch (_) {}

    return StudyMaterials(
      id: 'sm-$lessonId',
      lessonId: lessonId,
      mentorId: mentorId,
      summaryText: '📖 COHORT CURRICULUM: $programTitle\n\n'
          '$programDesc\n\n'
          '1. Foundation in the Word (2 Timothy 2:15)\n'
          'Every lasting work of God begins with deep, unhurried meditation on Scripture. A disciple does not merely read for information, but listens for transformation and obedience.\n\n'
          '2. The Rhythm of Secret Prayer & Voice Fellowship (Matthew 6:6 & Acts 2:42)\n'
          'Spiritual authority in public ministry flows directly from intimacy with the Father in secret prayer, reinforced by honest accountability and united voice prayer with fellow believers.\n\n'
          '3. Multiplication & Servant Leadership (2 Timothy 2:2)\n'
          'True maturity in the Kingdom is measured not by how many serve you, but by how faithfully you pour what you have received into reliable leaders who will teach others also.',
      flashcards: [
        FlashcardItem(
          id: 'fc-1',
          front: 'What is the core mandate of Paul in 2 Timothy 2:2?',
          back:
              'Entrust what you have heard to faithful believers who will be able to teach others also (4 generations of discipleship).',
        ),
        FlashcardItem(
          id: 'fc-2',
          front: 'According to Hebrews 11:1, how does Scripture define faith?',
          back:
              'Faith is the assurance of things hoped for, the conviction of things not seen.',
        ),
        FlashcardItem(
          id: 'fc-3',
          front: 'What four practices anchored the early church in Acts 2:42?',
          back:
              'The apostles\' teaching, fellowship (koinonia), the breaking of bread, and prayer.',
        ),
        FlashcardItem(
          id: 'fc-4',
          front: 'How did Jesus define greatness in leadership (Mark 10:43-45)?',
          back:
              'Whoever wants to become great among you must be your servant, just as the Son of Man came not to be served, but to serve.',
        ),
      ],
      quizQuestions: [
        QuizQuestionItem(
          id: 'q-1',
          question:
              'In 2 Timothy 2:2, how many spiritual generations of discipleship are mentioned?',
          options: const [
            'Two generations (Paul and Timothy)',
            'Four generations (Paul → Timothy → Faithful Men → Others Also)',
            'Three generations',
          ],
          correctIndex: 1,
          explanation:
              'Paul (1) instructs Timothy (2) to entrust the Word to faithful people (3) who will teach others also (4).',
        ),
        QuizQuestionItem(
          id: 'q-2',
          question:
              'According to Proverbs 27:17, how does God use fellowship to mature believers?',
          options: const [
            'Through isolated study alone',
            'As iron sharpens iron, so one person sharpens another',
            'By avoiding difficult conversations',
          ],
          correctIndex: 1,
          explanation:
              'Proverbs 27:17 highlights that mutual accountability and fellowship sharpen character and calling.',
        ),
        QuizQuestionItem(
          id: 'q-3',
          question:
              'What is the hallmark of Christ-like leadership in Mark 10:43-45?',
          options: const [
            'Humble servant leadership that lays down its life for others',
            'Title and public recognition',
            'Delegating all spiritual responsibility',
          ],
          correctIndex: 0,
          explanation:
              'Jesus taught that Kingdom authority is exercised through humility and service.',
        ),
      ],
    );
  }
}
