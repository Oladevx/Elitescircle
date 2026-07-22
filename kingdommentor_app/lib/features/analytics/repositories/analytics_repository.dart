import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kingdommentor_app/features/analytics/models/platform_analytics.dart';
import 'package:kingdommentor_app/features/analytics/models/mentor_analytics.dart';

class AnalyticsRepository {
  final SupabaseClient _supabase;
  final String _backendBaseUrl;

  AnalyticsRepository(this._supabase, {String? backendBaseUrl})
      : _backendBaseUrl = backendBaseUrl ?? 'http://localhost:3000';

  // Fetch Admin Platform Analytics
  Future<PlatformAnalytics> fetchAdminAnalytics() async {
    final response = await _supabase.rpc('get_admin_platform_analytics');
    return PlatformAnalytics.fromJson(response as Map<String, dynamic>);
  }

  // Fetch Mentor Performance Analytics
  Future<MentorAnalytics> fetchMentorAnalytics(String? mentorId) async {
    final response = await _supabase.rpc('get_mentor_performance_analytics', params: {
      'p_mentor_id': mentorId,
    });
    return MentorAnalytics.fromJson(response as Map<String, dynamic>);
  }

  // Admin Update User Account Status (Ban / Suspend)
  Future<void> updateUserStatus(String targetUserId, String status) async {
    await _supabase.rpc('admin_update_user_status', params: {
      'p_target_user_id': targetUserId,
      'p_status': status,
    });
  }

  // Download Financial CSV Report from NestJS API
  Future<Map<String, dynamic>> exportFinancialCsv() async {
    final url = Uri.parse('$_backendBaseUrl/api/v1/analytics/export-financial-csv');
    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to generate financial CSV export');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
