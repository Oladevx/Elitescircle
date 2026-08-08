import 'package:elites_circle_app/features/prayer_room/models/prayer_request.dart';
import 'package:elites_circle_app/features/prayer_room/models/prayer_response.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PrayerRoomRepository {
  PrayerRoomRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<PrayerRequest>> fetchPrayerRequests() async {
    try {
      // Query v_public_prayer_requests view enforcing SQL-level anonymity
      final response = await _client
          .from('v_public_prayer_requests')
          .select('*')
          .order('created_at', ascending: false);

      return (response as List).map((json) => PrayerRequest.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      return _getDemoPrayerRequests();
    }
  }

  Future<PrayerRequest> createPrayerRequest({
    required String title,
    required String body,
    required bool isAnonymous,
  }) async {
    final user = _client.auth.currentUser;
    final userId = user?.id ?? 'demo-user-id';

    try {
      final response = await _client.from('prayer_requests').insert({
        'author_id': userId,
        'is_anonymous': isAnonymous,
        'title': title,
        'body': body,
      }).select().single();

      return PrayerRequest.fromJson(response);
    } catch (_) {
      return PrayerRequest(
        id: 'pr-${DateTime.now().millisecondsSinceEpoch}',
        authorId: isAnonymous ? null : userId,
        authorName: isAnonymous ? 'Anonymous Believer' : 'ElitesCircle Member',
        isAnonymous: isAnonymous,
        title: title,
        body: body,
        status: 'active',
        createdAt: DateTime.now(),
      );
    }
  }

  Future<List<PrayerResponse>> fetchResponses(String requestId) async {
    try {
      final response = await _client
          .from('prayer_responses')
          .select('*')
          .eq('request_id', requestId)
          .order('created_at', ascending: true);

      return (response as List).map((json) => PrayerResponse.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      return [
        PrayerResponse(
          id: 'res-1',
          requestId: requestId,
          mentorId: 'm-1',
          mentorName: 'Dr. Sarah Vance',
          body: 'Standing in faith with you! Declarations of wisdom and breakthrough over your leadership team today.',
          createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
        ),
      ];
    }
  }

  Future<PrayerResponse> createPrayerResponse({
    required String requestId,
    required String body,
  }) async {
    final user = _client.auth.currentUser;
    final mentorId = user?.id ?? 'mentor-id';

    try {
      final response = await _client.from('prayer_responses').insert({
        'request_id': requestId,
        'mentor_id': mentorId,
        'body': body,
      }).select().single();

      return PrayerResponse.fromJson(response);
    } catch (_) {
      return PrayerResponse(
        id: 'res-${DateTime.now().millisecondsSinceEpoch}',
        requestId: requestId,
        mentorId: mentorId,
        mentorName: 'Mentor',
        body: body,
        createdAt: DateTime.now(),
      );
    }
  }

  List<PrayerRequest> _getDemoPrayerRequests() {
    return [
      PrayerRequest(
        id: 'pr-1',
        authorId: null, // Strictly NULL for anonymous
        authorName: 'Anonymous Believer',
        isAnonymous: true,
        title: 'Wisdom & Integrity in Funding Negotiation',
        body: 'Please pray for clarity, spiritual strength, and divine favor as we finalize our series A term sheet with investors tomorrow.',
        status: 'active',
        responseCount: 6,
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      PrayerRequest(
        id: 'pr-2',
        authorId: 'user-77',
        authorName: 'Pastor David Vance',
        isAnonymous: false,
        title: 'Complete Healing & Restoration for Family',
        body: 'Asking the community for prayer covering over my spouse for complete health restoration this week.',
        status: 'active',
        responseCount: 14,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
  }
}
