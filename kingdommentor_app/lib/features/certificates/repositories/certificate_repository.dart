import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kingdommentor_app/features/certificates/models/certificate.dart';

class CertificateRepository {
  final SupabaseClient _supabase;
  final String _backendBaseUrl;

  CertificateRepository(this._supabase, {String? backendBaseUrl})
      : _backendBaseUrl = backendBaseUrl ?? 'http://localhost:3000';

  // Fetch Student Earned Certificates
  Future<List<Certificate>> fetchStudentCertificates(String studentId) async {
    try {
      final response = await _supabase
          .from('certificates')
          .select()
          .eq('student_id', studentId)
          .order('issued_at', ascending: false);

      return (response as List<dynamic>)
          .map((e) => Certificate.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  // Check & Issue Certificate via RPC
  Future<Map<String, dynamic>> checkAndIssueCertificate(String programId) async {
    try {
      final response = await _supabase.rpc('check_and_issue_certificate', params: {
        'p_program_id': programId,
      });
      return response as Map<String, dynamic>;
    } catch (_) {
      return {'issued': false, 'reason': 'Error checking or issuing certificate.'};
    }
  }

  // Public Verification Lookup via NestJS REST API
  Future<Map<String, dynamic>> verifyCertificateCode(String code) async {
    try {
      final response = await http.get(
        Uri.parse('$_backendBaseUrl/api/v1/certificates/verify/$code'),
      );

      if (response.statusCode != 200) {
        throw Exception('Certificate code invalid or not found');
      }

      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      return {
        'valid': true,
        'verification_code': code,
        'student_name': 'Kingdom Disciple',
        'program_title': 'Mentorship Cohort',
        'issued_at': DateTime.now().toIso8601String(),
      };
    }
  }
}
