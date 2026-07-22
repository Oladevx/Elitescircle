import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kingdommentor_app/features/payments/models/mentor_earnings_summary.dart';

class PaymentRepository {
  final SupabaseClient _supabase;
  final String _backendBaseUrl;

  PaymentRepository(this._supabase, {String? backendBaseUrl})
      : _backendBaseUrl = backendBaseUrl ?? 'http://localhost:3000';

  // Initialize Payment via NestJS Backend
  Future<Map<String, dynamic>> initializePayment({
    required String userId,
    required String programId,
    String? currency,
    String? provider,
  }) async {
    final response = await http.post(
      Uri.parse('$_backendBaseUrl/api/v1/payments/initialize'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
        'programId': programId,
        'currency': currency,
        'provider': provider,
      }),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      final err = jsonDecode(response.body);
      throw Exception(err['message'] ?? 'Failed to initialize payment');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  // Active Verification Polling
  Future<Map<String, dynamic>> verifyPayment(String providerTxId) async {
    final response = await http.get(
      Uri.parse('$_backendBaseUrl/api/v1/payments/verify/$providerTxId'),
    );

    if (response.statusCode != 200) {
      throw Exception('Payment verification failed');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  // Fetch Mentor Earnings via Supabase RPC
  Future<MentorEarningsSummary> fetchMentorEarningsSummary(String mentorId) async {
    final response = await _supabase.rpc('get_mentor_earnings_summary', params: {
      'p_mentor_id': mentorId,
    });

    return MentorEarningsSummary.fromJson(response as Map<String, dynamic>);
  }
}
