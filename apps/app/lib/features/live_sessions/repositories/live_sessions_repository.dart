import 'package:dio/dio.dart';
import 'package:elites_circle_app/core/config/app_config.dart';
import 'package:elites_circle_app/features/live_sessions/models/live_session.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:elites_circle_app/core/network/dio_client.dart';
class LiveSessionsRepository {
  LiveSessionsRepository({SupabaseClient? client, Dio? dio})
      : _client = client ?? Supabase.instance.client,
        _dio = dio ?? createDio();

  final SupabaseClient _client;
  final Dio _dio;

  Future<Map<String, dynamic>?> fetchLiveKitToken(String sessionId) async {
    try {
      final session = _client.auth.currentSession;
      if (session == null) return null;

      final res = await _dio.post(
                '/live-sessions/$sessionId/livekit-token',
        options: Options(
          headers: {
            'Authorization': 'Bearer ${session.accessToken}',
          },
        ),
      );

      if (res.statusCode == 200 || res.statusCode == 201) {
        return res.data as Map<String, dynamic>;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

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
      'server_url': AppConfig.jitsiServerUrl,
      'status': 'scheduled',
    }).select().single();

    return LiveSession.fromJson(response);
  }

  Future<void> setEmergencyOverride(String sessionId, String overrideUrl) async {
    final uri = Uri.tryParse(overrideUrl.trim());
    if (uri == null || uri.scheme.toLowerCase() != 'https' || uri.host.isEmpty) {
      throw ArgumentError('Override URL must be a valid https URL.');
    }
    await _client.from('live_sessions').update({
      'override_url': overrideUrl.trim(),
    }).eq('id', sessionId);
  }

  Future<void> endSession(String sessionId) async {
    await _client.from('live_sessions').update({
      'status': 'ended',
      'ended_at': DateTime.now().toIso8601String(),
    }).eq('id', sessionId);
  }
}
