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
      return [];
    }
  }

  Future<List<ConsultationBooking>> fetchStudentBookings() async {
    final user = _client.auth.currentUser;
    final userId = user!.id;

    try {
      final response = await _client
          .from('bookings')
          .select('*')
          .eq('student_id', userId)
          .order('start_time', ascending: true);

      return (response as List).map((json) => ConsultationBooking.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<AvailabilitySlot> createAvailabilitySlot({
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    required String timezone,
  }) async {
    final user = _client.auth.currentUser;
    final mentorId = user!.id;

    final response = await _client.from('availability_slots').insert({
      'mentor_id': mentorId,
      'day_of_week': dayOfWeek,
      'start_time': startTime,
      'end_time': endTime,
      'timezone': timezone,
    }).select().single();

    return AvailabilitySlot.fromJson(response);
  }

  Future<ConsultationBooking> bookSlot({
    required String slotId,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    final user = _client.auth.currentUser;
    final studentId = user!.id;

    // Execute atomic hold-then-confirm RPC with row locking
    final response = await _client.rpc('book_slot_atomic', params: {
      'p_slot_id': slotId,
      'p_student_id': studentId,
      'p_start_time': startTime.toIso8601String(),
      'p_end_time': endTime.toIso8601String(),
    });

    return ConsultationBooking.fromJson(response as Map<String, dynamic>);
  }

  Future<void> cancelBooking(String bookingId) async {
    await _client.from('bookings').update({
      'status': 'cancelled',
      'cancelled_at': DateTime.now().toIso8601String(),
    }).eq('id', bookingId);
  }
}
