import 'package:flutter_test/flutter_test.dart';
import 'package:kingdommentor_app/features/programs/models/mentorship_program.dart';

void main() {
  group('Phase 2 Mentorship Programs Unit Tests', () {
    test('ProgramType & Status Enum Parsing', () {
      expect(ProgramTypeExtension.fromDbString('free'), ProgramType.free);
      expect(ProgramTypeExtension.fromDbString('paid_one_time'), ProgramType.paidOneTime);
      expect(ProgramTypeExtension.fromDbString('paid_monthly'), ProgramType.paidMonthly);

      expect(ProgramStatusExtension.fromDbString('draft'), ProgramStatus.draft);
      expect(ProgramStatusExtension.fromDbString('published'), ProgramStatus.published);
      expect(ProgramStatusExtension.fromDbString('full'), ProgramStatus.full);
    });

    test('MentorshipProgram capacity calculation', () {
      final json = {
        'id': '22222222-2222-2222-2222-222222222222',
        'mentor_id': '11111111-1111-1111-1111-111111111111',
        'title': 'School of the Prophets 101',
        'description': 'A comprehensive 6-week spiritual development course.',
        'program_type': 'free',
        'price': 0.0,
        'currency': 'USD',
        'max_students': 10,
        'enrolled_count': 10,
        'duration_weeks': 6,
        'status': 'full',
        'created_at': '2026-01-01T00:00:00.000Z',
        'updated_at': '2026-01-01T00:00:00.000Z',
      };

      final program = MentorshipProgram.fromJson(json);
      expect(program.isFull, true);
      expect(program.isUnlimited, false);
      expect(program.title, 'School of the Prophets 101');
    });
  });
}
