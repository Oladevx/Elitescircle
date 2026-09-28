import 'package:dio/dio.dart';
import 'package:elites_circle_app/core/config/app_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:elites_circle_app/core/network/dio_client.dart';
class SessionRecordingRepository {
  SessionRecordingRepository({SupabaseClient? client, Dio? dio})
      : _client = client ?? Supabase.instance.client,
        _dio = dio ?? createDio();

  final SupabaseClient _client;
  final Dio _dio;

  Future<void> optInRecording(String sessionId, bool optIn) async {
    await _client.from('live_sessions').update({
      'is_recording_enabled': optIn,
      'recording_status': optIn ? 'recording' : 'none',
    }).eq('id', sessionId);
  }

  /// Requests a short-lived signed playback URL from the NestJS API, which
  /// verifies the caller's access (host / enrolled / booking participant)
  /// and that the recording is in the `ready` state before signing.
  Future<String> fetchSignedRecordingUrl(String sessionId) async {
    final session = _client.auth.currentSession;
    if (session == null) {
      throw Exception('Please sign in to watch recordings.');
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '${AppConfig.apiBaseUrl}/downloads/live-sessions/$sessionId/recording',
        options: Options(
          headers: {'Authorization': 'Bearer ${session.accessToken}'},
        ),
      );

      final data = response.data;
      if (data?['url'] is String) {
        return data!['url'] as String;
      }

      throw Exception('Recording service returned an unexpected response.');
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['message'] is String) {
        throw Exception(data['message'] as String);
      }
      if (e.response?.statusCode == 404) {
        throw Exception('The recording for this session is not available yet.');
      }
      throw Exception('Could not load this recording. Check your connection and try again.');
    }
  }

  Future<void> simulateMidSessionFailure(String sessionId, String reason) async {
    await _client.from('live_sessions').update({
      'recording_status': 'failed',
      'recording_failure_reason': reason,
    }).eq('id', sessionId);
  }
}
