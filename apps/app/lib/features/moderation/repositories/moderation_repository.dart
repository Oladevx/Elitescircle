import 'package:elites_circle_app/features/moderation/models/community_report.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ModerationRepository {
  ModerationRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<void> submitReport({
    required String targetType,
    required String targetId,
    required String reason,
  }) async {
    final user = _client.auth.currentUser;
    final userId = user!.id;

    await _client.from('reports').insert({
      'target_type': targetType,
      'target_id': targetId,
      'reporter_id': userId,
      'reason': reason,
      'status': 'pending',
    });
  }

  Future<void> moderatePost({
    required String postId,
    required String action, // 'pin', 'unpin', 'delete'
  }) async {
    final user = _client.auth.currentUser;
    final userId = user!.id;

    await _client.rpc('moderate_post_atomic', params: {
      'p_post_id': postId,
      'p_action': action,
      'p_actor_id': userId,
    });
  }

  Future<List<CommunityReport>> fetchAdminReportQueue() async {
    final response = await _client
        .from('reports')
        .select('*')
        .eq('status', 'pending')
        .order('created_at', ascending: false);

    return (response as List).map((json) => CommunityReport.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<void> resolveReport({
    required String reportId,
    required String status, // 'resolved' or 'dismissed'
    String? notes,
  }) async {
    final user = _client.auth.currentUser;
    final adminId = user!.id;

    await _client.from('reports').update({
      'status': status,
      'resolved_at': DateTime.now().toIso8601String(),
      'resolved_by': adminId,
      'resolution_notes': notes,
    }).eq('id', reportId);
  }
}
