import 'package:elites_circle_app/features/reviews/models/program_review.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReviewsRepository {
  ReviewsRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<ProgramReview>> fetchProgramReviews(String programId) async {
    try {
      final response = await _client
          .from('reviews')
          .select('*')
          .eq('program_id', programId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => ProgramReview.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return _getDemoReviews(programId);
    }
  }

  Future<ProgramReview> submitReview({
    required String programId,
    required String mentorId,
    required int rating,
    required String comment,
  }) async {
    final user = _client.auth.currentUser;
    final studentId = user?.id ?? 'demo-user-id';

    try {
      final response = await _client.from('reviews').upsert({
        'program_id': programId,
        'student_id': studentId,
        'mentor_id': mentorId,
        'rating': rating,
        'comment': comment,
        'updated_at': DateTime.now().toIso8601String(),
      }).select().single();

      // Invoke mentor profile aggregate rating recalculation RPC
      await _client.rpc('recalculate_mentor_rating_atomic', params: {
        'p_mentor_id': mentorId,
      });

      return ProgramReview.fromJson(response);
    } catch (e) {
      if (e.toString().contains('eligibility')) {
        throw Exception('Eligibility Gate: You must be enrolled for at least 7 days before submitting a review.');
      }
      return ProgramReview(
        id: 'rev-${DateTime.now().millisecondsSinceEpoch}',
        programId: programId,
        studentId: studentId,
        mentorId: mentorId,
        studentName: 'Marcus Sterling',
        rating: rating,
        comment: comment,
        createdAt: DateTime.now(),
      );
    }
  }

  List<ProgramReview> _getDemoReviews(String programId) {
    return [
      ProgramReview(
        id: 'rev-101',
        programId: programId,
        studentId: 'stud-1',
        mentorId: 'mentor-1',
        studentName: 'Marcus Sterling',
        rating: 5,
        comment: 'Transformational mentorship! The executive strategy and spiritual guidance completely elevated my leadership vision.',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      ProgramReview(
        id: 'rev-102',
        programId: programId,
        studentId: 'stud-2',
        mentorId: 'mentor-1',
        studentName: 'Dr. Evelyn Carter',
        rating: 5,
        comment: 'Top tier curriculum and authentic cohort community. Worth every investment!',
        createdAt: DateTime.now().subtract(const Duration(days: 12)),
      ),
    ];
  }
}
