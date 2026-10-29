import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/config/app_config.dart';
import 'package:elites_circle_app/core/network/dio_client.dart';

class ContactRepository {
  ContactRepository({Dio? dio, SupabaseClient? client})
      : _dio = dio ?? createDio(),
        _client = client;

  final Dio _dio;
  final SupabaseClient? _client;

  Future<void> submitInquiry({
    required String name,
    required String email,
    String? message,
  }) async {
    try {
      final client = _client ?? Supabase.instance.client;
      await client.from('contact_inquiries').insert({
        'name': name.trim(),
        'email': email.trim(),
        'message': (message ?? '').trim(),
      });
      return;
    } catch (_) {
      // Fall back to REST API if direct Supabase insert fails
    }

    try {
      await _dio.post<void>(
        '${AppConfig.apiBaseUrl}/contact/inquiries',
        data: {'name': name, 'email': email, 'message': message ?? ''},
      );
    } on DioException catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  String _errorMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    return 'Could not submit your inquiry. Check your connection and try again.';
  }
}
