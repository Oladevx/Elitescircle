import 'package:supabase_flutter/supabase_flutter.dart';

class SessionRecordingRepository {
  SessionRecordingRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<void> optInRecording(String sessionId, bool optIn) async {
    await _client.from('live_sessions').update({
      'is_recording_enabled': optIn,
      'recording_status': optIn ? 'recording' : 'none',
    }).eq('id', sessionId);
  }

  Future<String> fetchSignedRecordingUrl(String sessionId) async {
    throw UnimplementedError('Signed recording URLs require the backend R2 service to be wired.');
  }

  Future<void> simulateMidSessionFailure(String sessionId, String reason) async {
    await _client.from('live_sessions').update({
      'recording_status': 'failed',
      'recording_failure_reason': reason,
    }).eq('id', sessionId);
  }
}
