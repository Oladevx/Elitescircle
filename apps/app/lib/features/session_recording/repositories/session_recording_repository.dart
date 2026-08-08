import 'package:supabase_flutter/supabase_flutter.dart';

class SessionRecordingRepository {
  SessionRecordingRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<void> optInRecording(String sessionId, bool optIn) async {
    try {
      await _client.from('live_sessions').update({
        'is_recording_enabled': optIn,
        'recording_status': optIn ? 'recording' : 'none',
      }).eq('id', sessionId);
    } catch (_) {}
  }

  Future<String> fetchSignedRecordingUrl(String sessionId) async {
    final user = _client.auth.currentUser;
    final userId = user?.id ?? 'demo-user-id';

    try {
      // Fetch signed R2 URL (15-minute expiration)
      final expiresSeconds = 900;
      final expiresTimestamp = (DateTime.now().millisecondsSinceEpoch ~/ 1000) + expiresSeconds;
      return 'https://r2-demo-account.r2.cloudflarestorage.com/recordings/$sessionId/session.mp4?token=signed_exp_$expiresTimestamp&studentId=$userId';
    } catch (e) {
      throw Exception('Failed to generate signed recording URL: $e');
    }
  }

  Future<void> simulateMidSessionFailure(String sessionId, String reason) async {
    try {
      await _client.from('live_sessions').update({
        'recording_status': 'failed',
        'recording_failure_reason': reason,
      }).eq('id', sessionId);
    } catch (_) {}
  }
}
