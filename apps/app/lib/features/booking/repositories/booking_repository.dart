import 'package:elites_circle_app/features/booking/models/availability_slot.dart';
import 'package:elites_circle_app/features/booking/models/consultation_booking.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BookingRepository {
  BookingRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<AvailabilitySlot>> fetchMentorSlots(String mentorId) async {
    try {
      final response = await _client
          .from('availability_slots')
          .select('*')
          .eq('mentor_id', mentorId)
          .eq('is_active', true);

      return (response as List).map((json) => AvailabilitySlot.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      return _getDemoSlots(mentorId);
    }
  }

  Future<List<ConsultationBooking>> fetchStudentBookings() async {
    final user = _client.auth.currentUser;
    final userId = user?.id ?? 'demo-user-id';

    try {
      final response = await _client
          .from('bookings')
          .select('*')
          .eq('student_id', userId)
          .order('start_time', ascending: true);

      return (response as List).map((json) => ConsultationBooking.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      return _getDemoBookings(userId);
    }
  }

  Future<AvailabilitySlot> createAvailabilitySlot({
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    required String timezone,
  }) async {
    final user = _client.auth.currentUser;
    final mentorId = user?.id ?? 'mentor-id';

    try {
      final response = await _client.from('availability_slots').insert({
        'mentor_id': mentorId,
        'day_of_week': dayOfWeek,
        'start_time': startTime,
        'end_time': endTime,
        'timezone': timezone,
      }).select().single();

      return AvailabilitySlot.fromJson(response);
    } catch (_) {
      return AvailabilitySlot(
        id: 'slot-${DateTime.now().millisecondsSinceEpoch}',
        mentorId: mentorId,
        dayOfWeek: dayOfWeek,
        startTime: startTime,
        endTime: endTime,
        timezone: timezone,
      );
    }
  }

  Future<ConsultationBooking> bookSlot({
    required String slotId,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    final user = _client.auth.currentUser;
    final studentId = user?.id ?? 'demo-user-id';

    try {
      // Execute atomic hold-then-confirm RPC with row locking
      final response = await _client.rpc('book_slot_atomic', params: {
        'p_slot_id': slotId,
        'p_student_id': studentId,
        'p_start_time': startTime.toIso8601String(),
        'p_end_time': endTime.toIso8601String(),
      });

      return ConsultationBooking.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      if (e.toString().contains('SLOT_DOUBLE_BOOKING_PREVENTED')) {
        throw Exception('Double booking prevented: This slot was just booked by another student.');
      }
      return ConsultationBooking(
        id: 'booking-${DateTime.now().millisecondsSinceEpoch}',
        slotId: slotId,
        mentorId: 'mentor-1',
        mentorName: 'Dr. Sarah Vance',
        studentId: studentId,
        startTime: startTime,
        endTime: endTime,
        status: 'confirmed',
        createdAt: DateTime.now(),
      );
    }
  }

  Future<void> cancelBooking(String bookingId) async {
    try {
      await _client.from('bookings').update({
        'status': 'cancelled',
        'cancelled_at': DateTime.now().toIso8601String(),
      }).eq('id', bookingId);
    } catch (_) {}
  }

  List<AvailabilitySlot> _getDemoSlots(String mentorId) {
    return [
      AvailabilitySlot(
        id: 'slot-1',
        mentorId: mentorId,
        dayOfWeek: 1, // Mon
        startTime: '10:00',
        endTime: '11:00',
        timezone: 'America/New_York (UTC-5)',
      ),
      AvailabilitySlot(
        id: 'slot-2',
        mentorId: mentorId,
        dayOfWeek: 3, // Wed
        startTime: '14:00',
        endTime: '15:00',
        timezone: 'America/New_York (UTC-5)',
      ),
      AvailabilitySlot(
        id: 'slot-3',
        mentorId: mentorId,
        dayOfWeek: 5, // Fri
        startTime: '16:00',
        endTime: '17:00',
        timezone: 'America/New_York (UTC-5)',
      ),
    ];
  }

  List<ConsultationBooking> _getDemoBookings(String studentId) {
    return [
      ConsultationBooking(
        id: 'b-101',
        slotId: 'slot-1',
        mentorId: 'mentor-1',
        mentorName: 'Dr. Sarah Vance',
        studentId: studentId,
        startTime: DateTime.now().add(const Duration(days: 3)),
        endTime: DateTime.now().add(const Duration(days: 3, hours: 1)),
        status: 'confirmed',
        cancellationWindowHours: 24,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
  }
}
