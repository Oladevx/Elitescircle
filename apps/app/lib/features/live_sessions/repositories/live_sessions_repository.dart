import 'package:elites_circle_app/features/live_sessions/models/live_session.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LiveSessionsRepository {
  LiveSessionsRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<LiveSession>> fetchLiveSessions() async {
    try {
      final response = await _client
          .from('live_sessions')
          .select('*')
          .neq('status', 'ended')
          .order('scheduled_at', ascending: true);

      return (response as List).map((json) => LiveSession.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      return _getDemoSessions();
    }
  }

  Future<LiveSession> createSession({
    required String title,
    String? mentorshipId,
  }) async {
    final user = _client.auth.currentUser;
    final hostId = user?.id ?? 'mentor-id';

    final slug = title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');
    final roomName = 'elitescircle-${slug.isEmpty ? 'bible-study-circle' : slug}';

    try {
      final response = await _client.from('live_sessions').insert({
        'host_id': hostId,
        'mentorship_id': mentorshipId,
        'title': title,
        'room_name': roomName,
        'server_url': 'https://meet.jit.si',
        'status': 'scheduled',
      }).select().single();

      return LiveSession.fromJson(response);
    } catch (_) {
      return LiveSession(
        id: 'session-${DateTime.now().millisecondsSinceEpoch}',
        hostId: hostId,
        mentorshipId: mentorshipId,
        title: title,
        roomName: roomName,
        status: 'scheduled',
        scheduledAt: DateTime.now(),
        createdAt: DateTime.now(),
      );
    }
  }

  Future<void> setEmergencyOverride(String sessionId, String overrideUrl) async {
    try {
      await _client.from('live_sessions').update({
        'override_url': overrideUrl,
      }).eq('id', sessionId);
    } catch (_) {}
  }

  Future<void> endSession(String sessionId) async {
    try {
      await _client.from('live_sessions').update({
        'status': 'ended',
        'ended_at': DateTime.now().toIso8601String(),
      }).eq('id', sessionId);
    } catch (_) {}
  }

  List<LiveSession> _getDemoSessions() {
    return [
      LiveSession(
        id: 'sess-1',
        hostId: 'mentor-1',
        title: '🔴 Live Session: Christian Leadership & Economics',
        roomName: 'elitescircle-executive-leadership-economics',
        serverUrl: 'https://meet.jit.si',
        status: 'live',
        scheduledAt: DateTime.now(),
        createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
      ),
    ];
  }
}
