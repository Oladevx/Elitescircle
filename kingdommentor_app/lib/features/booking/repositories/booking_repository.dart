import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kingdommentor_app/features/booking/models/mentor_availability.dart';
import 'package:kingdommentor_app/features/booking/models/consultation_booking.dart';

class BookingRepository {
  final SupabaseClient _supabase;

  BookingRepository(this._supabase);

  // Fetch Mentor Availability Setup
  Future<List<MentorAvailability>> fetchMentorAvailability(String mentorId) async {
    final response = await _supabase
        .from('mentor_availability_schedules')
        .select()
        .eq('mentor_id', mentorId);

    return (response as List<dynamic>)
        .map((e) => MentorAvailability.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Save Mentor Availability Weekly Schedule
  Future<void> saveMentorAvailability({
    required String mentorId,
    required int dayOfWeek,
    required String startTimeUtc,
    required String endTimeUtc,
    required double consultationFee,
  }) async {
    await _supabase.from('mentor_availability_schedules').upsert({
      'mentor_id': mentorId,
      'day_of_week': dayOfWeek,
      'start_time_utc': startTimeUtc,
      'end_time_utc': endTimeUtc,
      'consultation_fee': consultationFee,
      'is_active': true,
    });
  }

  // Hold Consultation Slot (RPC)
  Future<Map<String, dynamic>> holdConsultationSlot({
    required String mentorId,
    required DateTime startTime,
    required DateTime endTime,
    String? studentNotes,
  }) async {
    final response = await _supabase.rpc('hold_consultation_slot', params: {
      'p_mentor_id': mentorId,
      'p_start_time': startTime.toIso8601String(),
      'p_end_time': endTime.toIso8601String(),
      'p_student_notes': studentNotes,
    });

    return response as Map<String, dynamic>;
  }

  // Confirm Consultation Payment (RPC)
  Future<void> confirmConsultationPayment(String bookingId, String? paymentTxId) async {
    await _supabase.rpc('confirm_consultation_payment', params: {
      'p_booking_id': bookingId,
      'p_payment_tx_id': paymentTxId,
    });
  }

  // Fetch Bookings for User
  Future<List<ConsultationBooking>> fetchUserBookings(String userId, bool isMentor) async {
    final field = isMentor ? 'mentor_id' : 'student_id';
    final response = await _supabase
        .from('consultation_bookings')
        .select()
        .eq(field, userId)
        .order('start_time', ascending: true);

    return (response as List<dynamic>)
        .map((e) => ConsultationBooking.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
