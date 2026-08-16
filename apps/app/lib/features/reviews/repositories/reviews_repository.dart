import 'package:elites_circle_app/features/reviews/models/program_review.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReviewsRepository {
  ReviewsRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<ProgramReview>> fetchProgramReviews(String programId) async {
    final response = await _client
        .from('reviews')
        .select('*')
        .eq('program_id', programId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => ProgramReview.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<ProgramReview> submitReview({
    required String programId,
    required String mentorId,
    required int rating,
    required String comment,
  }) async {
    final user = _client.auth.currentUser;
    final studentId = user!.id;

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
  }
}
