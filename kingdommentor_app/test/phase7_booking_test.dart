import 'package:flutter_test/flutter_test.dart';
import 'package:kingdommentor_app/features/booking/models/mentor_availability.dart';
import 'package:kingdommentor_app/features/booking/models/consultation_booking.dart';

void main() {
  group('Phase 7 Booking Unit Tests', () {
    test('MentorAvailability JSON parsing', () {
      final json = {
        'id': '77777777-7777-7777-7777-777777777777',
        'mentor_id': '11111111-1111-1111-1111-111111111111',
        'day_of_week': 2,
        'start_time_utc': '14:00:00',
        'end_time_utc': '18:00:00',
        'slot_duration_minutes': 60,
        'buffer_minutes': 15,
        'consultation_fee': 50.0,
        'is_active': true,
      };

      final avail = MentorAvailability.fromJson(json);
      expect(avail.dayOfWeek, 2);
      expect(avail.consultationFee, 50.0);
      expect(avail.slotDurationMinutes, 60);
    });

    test('ConsultationBooking status parsing', () {
      final json = {
        'id': '88888888-8888-8888-8888-888888888888',
        'mentor_id': '11111111-1111-1111-1111-111111111111',
        'student_id': '22222222-2222-2222-2222-222222222222',
        'start_time': '2026-01-01T14:00:00.000Z',
        'end_time': '2026-01-01T15:00:00.000Z',
        'status': 'confirmed',
        'fee_amount': 50.0,
        'meeting_link': 'https://meet.jit.si/KingdomMentor-88888888',
      };

      final booking = ConsultationBooking.fromJson(json);
      expect(booking.status, BookingStatus.confirmed);
      expect(booking.meetingLink, 'https://meet.jit.si/KingdomMentor-88888888');
    });
  });
}
