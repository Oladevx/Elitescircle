import 'package:flutter_test/flutter_test.dart';
import 'package:kingdommentor_app/features/certificates/models/certificate.dart';

void main() {
  group('Phase 6 Certificates Unit Tests', () {
    test('Certificate JSON parsing and snapshot verification', () {
      final json = {
        'id': '66666666-6666-6666-6666-666666666666',
        'verification_code': 'KM-2026-X8Y9Z0',
        'program_id': '22222222-2222-2222-2222-222222222222',
        'student_id': '11111111-1111-1111-1111-111111111111',
        'mentor_id': '77777777-7777-7777-7777-777777777777',
        'student_name_snapshot': 'Bro. Simon Okaiyeto',
        'program_title_snapshot': 'Apostolic Intercession & Prophetic School',
        'mentor_name_snapshot': 'Apostle Timothy',
        'mentor_title_snapshot': 'apostle',
        'pdf_url': 'https://storage.kingdommentor.org/certificates/KM-2026-X8Y9Z0.pdf',
        'status': 'issued',
        'issued_at': '2026-01-01T00:00:00.000Z',
      };

      final cert = Certificate.fromJson(json);
      expect(cert.verificationCode, 'KM-2026-X8Y9Z0');
      expect(cert.studentNameSnapshot, 'Bro. Simon Okaiyeto');
      expect(cert.status, 'issued');
    });
  });
}
