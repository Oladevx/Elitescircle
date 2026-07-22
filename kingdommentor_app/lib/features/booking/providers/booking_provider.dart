import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/booking/models/mentor_availability.dart';
import 'package:kingdommentor_app/features/booking/models/consultation_booking.dart';
import 'package:kingdommentor_app/features/booking/repositories/booking_repository.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository(ref.watch(supabaseClientProvider));
});

final mentorAvailabilityProvider = FutureProvider.family<List<MentorAvailability>, String>((ref, mentorId) async {
  return ref.watch(bookingRepositoryProvider).fetchMentorAvailability(mentorId);
});

final userBookingsProvider = FutureProvider.family<List<ConsultationBooking>, bool>((ref, isMentor) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref.watch(bookingRepositoryProvider).fetchUserBookings(user.id, isMentor);
});
