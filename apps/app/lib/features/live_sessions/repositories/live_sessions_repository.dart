import 'package:elites_circle_app/features/live_sessions/models/live_session.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LiveSessionsRepository {
  LiveSessionsRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<LiveSession>> fetchLiveSessions() async {
    final response = await _client
        .from('live_sessions')
        .select('*')
        .neq('status', 'ended')
        .order('scheduled_at', ascending: true);

    return (response as List).map((json) => LiveSession.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<LiveSession> createSession({
    required String title,
    String? mentorshipId,
  }) async {
    final user = _client.auth.currentUser;
    final hostId = user!.id;

    final slug = title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');
    final roomName = 'elitescircle-${slug.isEmpty ? 'bible-study-circle' : slug}';

    final response = await _client.from('live_sessions').insert({
      'host_id': hostId,
      'mentorship_id': mentorshipId,
      'title': title,
      'room_name': roomName,
      'server_url': 'https://meet.jit.si',
      'status': 'scheduled',
    }).select().single();

    return LiveSession.fromJson(response);
  }

  Future<void> setEmergencyOverride(String sessionId, String overrideUrl) async {
    await _client.from('live_sessions').update({
      'override_url': overrideUrl,
    }).eq('id', sessionId);
  }

  Future<void> endSession(String sessionId) async {
    await _client.from('live_sessions').update({
      'status': 'ended',
      'ended_at': DateTime.now().toIso8601String(),
    }).eq('id', sessionId);
  }
}
