import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kingdommentor_app/features/live/models/live_session.dart';

class LiveRepository {
  final SupabaseClient _supabase;

  LiveRepository(this._supabase);

  // Fetch Program Live Sessions
  Future<List<LiveSession>> fetchProgramLiveSessions(String programId) async {
    final response = await _supabase
        .from('live_sessions')
        .select()
        .eq('program_id', programId)
        .order('scheduled_start_time', ascending: true);

    return (response as List<dynamic>)
        .map((e) => LiveSession.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Get Live Session Access via RPC (Enforces Enrollment & Returns Room Credentials)
  Future<Map<String, dynamic>> getLiveSessionAccess(String sessionId) async {
    final response = await _supabase.rpc('get_live_session_access', params: {
      'p_session_id': sessionId,
    });
    return response as Map<String, dynamic>;
  }

  // Start Live Session (Mentor RPC)
  Future<void> startLiveSession(String sessionId) async {
    await _supabase.rpc('start_live_session', params: {
      'p_session_id': sessionId,
    });
  }

  // End Live Session (Mentor RPC)
  Future<void> endLiveSession(String sessionId) async {
    await _supabase.rpc('end_live_session', params: {
      'p_session_id': sessionId,
    });
  }

  // Set Fallback Meeting URL (Zoom / Meet Override)
  Future<void> setFallbackUrl(String sessionId, String fallbackUrl) async {
    await _supabase.rpc('set_session_fallback_url', params: {
      'p_session_id': sessionId,
      'p_url': fallbackUrl,
    });
  }
}
