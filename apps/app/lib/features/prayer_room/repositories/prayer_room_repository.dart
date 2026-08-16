import 'package:elites_circle_app/features/prayer_room/models/prayer_request.dart';
import 'package:elites_circle_app/features/prayer_room/models/prayer_response.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PrayerRoomRepository {
  PrayerRoomRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<PrayerRequest>> fetchPrayerRequests() async {
    // Query v_public_prayer_requests view enforcing SQL-level anonymity
    final response = await _client
        .from('v_public_prayer_requests')
        .select('*')
        .order('created_at', ascending: false);

    return (response as List).map((json) => PrayerRequest.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<PrayerRequest> createPrayerRequest({
    required String title,
    required String body,
    required bool isAnonymous,
  }) async {
    final user = _client.auth.currentUser;
    final userId = user!.id;

    final response = await _client.from('prayer_requests').insert({
      'author_id': userId,
      'is_anonymous': isAnonymous,
      'title': title,
      'body': body,
    }).select().single();

    return PrayerRequest.fromJson(response);
  }

  Future<List<PrayerResponse>> fetchResponses(String requestId) async {
    final response = await _client
        .from('prayer_responses')
        .select('*')
        .eq('request_id', requestId)
        .order('created_at', ascending: true);

    return (response as List).map((json) => PrayerResponse.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<PrayerResponse> createPrayerResponse({
    required String requestId,
    required String body,
  }) async {
    final user = _client.auth.currentUser;
    final mentorId = user!.id;

    final response = await _client.from('prayer_responses').insert({
      'request_id': requestId,
      'mentor_id': mentorId,
      'body': body,
    }).select().single();

    return PrayerResponse.fromJson(response);
  }
}
