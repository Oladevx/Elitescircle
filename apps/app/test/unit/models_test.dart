import 'package:flutter_test/flutter_test.dart';
import 'package:elites_circle_app/features/community/models/discussion_post.dart';
import 'package:elites_circle_app/features/mentor_analytics/models/mentor_analytics_summary.dart';
import 'package:elites_circle_app/features/ai_study_companion/models/study_materials.dart';

void main() {
  group('Domain Models & JSON Serialization Tests', () {
    test('DiscussionPost correctly serializes and flags type helpers', () {
      final json = {
        'id': 'post-401',
        'mentorship_id': 'mentor-pg-1',
        'author_id': 'usr-88',
        'author_name': 'Pastor David',
        'author_avatar': 'https://example.com/avatar.jpg',
        'type': 'testimony',
        'body': 'Praising God for spiritual breakthrough today!',
        'comment_count': 7,
        'created_at': '2026-08-25T12:00:00.000Z',
      };

      final post = DiscussionPost.fromJson(json);

      expect(post.id, 'post-401');
      expect(post.mentorshipId, 'mentor-pg-1');
      expect(post.authorId, 'usr-88');
      expect(post.authorName, 'Pastor David');
      expect(post.isTestimony, isTrue);
      expect(post.isAnnouncement, isFalse);
      expect(post.commentCount, 7);

      final exportedJson = post.toJson();
      expect(exportedJson['id'], 'post-401');
      expect(exportedJson['type'], 'testimony');
    });

    test('MentorAnalyticsSummary calculates formattedRevenue and defaults safely', () {
      final json = {
        'mentor_id': 'm-123',
        'total_revenue_cents': 250000,
        'active_enrollments': 25,
        'completion_rate_percent': 92.5,
        'engagement_posts_count': 44,
        'attendance_rate_percent': 88.0,
        'rollup_date': '2026-08-25',
      };

      final summary = MentorAnalyticsSummary.fromJson(json);

      expect(summary.mentorId, 'm-123');
      expect(summary.totalRevenueCents, 250000);
      expect(summary.formattedRevenue, '\$2500.00');
      expect(summary.activeEnrollments, 25);
      expect(summary.completionRatePercent, 92.5);
    });

    test('StudyMaterials parses flashcards, quizzes, and explanations', () {
      final json = {
        'id': 'sm-1',
        'lesson_id': 'les-1',
        'mentor_id': 'men-1',
        'summary_text': 'Core discipleship principles from Hebrews 11.',
        'flashcards': [
          {'id': 'fc-1', 'front': 'What is Faith?', 'back': 'Hebrews 11:1 substance of things hoped for.'}
        ],
        'quiz_questions': [
          {
            'id': 'q-1',
            'question': 'Who walked with God and was no more?',
            'options': ['Enoch', 'Moses', 'Noah'],
            'correct_index': 0,
            'explanation': 'Genesis 5:24 & Hebrews 11:5.'
          }
        ]
      };

      final materials = StudyMaterials.fromJson(json);

      expect(materials.id, 'sm-1');
      expect(materials.summaryText, contains('Hebrews 11'));
      expect(materials.flashcards.length, 1);
      expect(materials.flashcards.first.front, 'What is Faith?');
      expect(materials.quizQuestions.length, 1);
      expect(materials.quizQuestions.first.correctIndex, 0);
      expect(materials.quizQuestions.first.options.first, 'Enoch');
    });
  });
}
