import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/booking/models/availability_slot.dart';
import 'package:elites_circle_app/features/booking/models/consultation_booking.dart';
import 'package:elites_circle_app/features/booking/repositories/booking_repository.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:elites_circle_app/core/utils/safe_parse.dart';
final availableSlotsProvider =
    FutureProvider.family<List<AvailabilitySlot>, String>((ref, mentorId) async {
  final repo = BookingRepository();
  return repo.fetchMentorSlots(mentorId);
});

final studentBookingsProvider = FutureProvider<List<ConsultationBooking>>((ref) async {
  final repo = BookingRepository();
  return repo.fetchStudentBookings();
});

class StudentBookingScreen extends ConsumerStatefulWidget {
  const StudentBookingScreen({
    this.mentorId = '',
    this.mentorName = 'Mentor',
    super.key,
  });

  final String mentorId;
  final String mentorName;

  @override
  ConsumerState<StudentBookingScreen> createState() => _StudentBookingScreenState();
}

class _StudentBookingScreenState extends ConsumerState<StudentBookingScreen> {
  AvailabilitySlot? _selectedSlot;
  bool _isBooking = false;

  Future<void> _confirmBooking() async {
    if (_selectedSlot == null) {
      ECSnackbar.show(context, message: 'Please select an available consultation slot.');
      return;
    }

    setState(() => _isBooking = true);

    try {
      final repo = BookingRepository();
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day + 2, 10, 0);
      final end = start.add(Duration(minutes: _selectedSlot!.slotDurationMinutes));

      await repo.bookSlot(
        slotId: _selectedSlot!.id,
        startTime: start,
        endTime: end,
      );

      ref.invalidate(studentBookingsProvider);
      ref.invalidate(availableSlotsProvider(widget.mentorId));

      if (mounted) {
        ECSnackbar.show(
          context,
          message: '🎉 Consultation slot booked! Confirmation email and calendar invite sent.',
        );
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(
          context,
          message: e.toString().replaceAll('Exception: ', ''),
          type: ECSnackbarType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }

  Future<void> _cancelBooking(ConsultationBooking booking) async {
    final isFree = booking.isEligibleForFreeCancellation;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Consultation'),
        content: Text(
          isFree
              ? 'Free cancellation (>=24h before session). You are eligible for a full refund/reschedule.'
              : '⚠️ Late cancellation (<24h before session). Non-refundable under policy rules. Proceed?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep Booking'),
          ),
          ECButton(
            label: 'Cancel Booking',
            variant: ECButtonVariant.danger,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final repo = BookingRepository();
      await repo.cancelBooking(booking.id);
      ref.invalidate(studentBookingsProvider);
      if (mounted) {
        ECSnackbar.show(
          context,
          message: isFree
              ? 'Booking cancelled with full refund eligibility.'
              : 'Booking cancelled under late cancellation policy.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final slotsAsync = ref.watch(availableSlotsProvider(widget.mentorId));
    final bookingsAsync = ref.watch(studentBookingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book 1-on-1 Consultation'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(availableSlotsProvider(widget.mentorId));
              ref.invalidate(studentBookingsProvider);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mentor Header Card
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      child: Text(
                        widget.mentorName[0].toUpperCase(),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.mentorName,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 2),
                          const Text('Leadership & Mentorship Consultation'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            Text(
              'Select Bookable Slot',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text('All times displayed with explicit timezone conversion.'),
            const SizedBox(height: AppSpacing.md),

            slotsAsync.when(
              data: (slots) {
                if (slots.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Text('No bookable slots available for this mentor.'),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: slots.length,
                  separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final s = slots[index];
                    final isSelected = _selectedSlot?.id == s.id;

                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        side: BorderSide(
                          color: isSelected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: RadioListTile<AvailabilitySlot>(
                        value: s,
                        groupValue: _selectedSlot,
                        isThreeLine: true,
                        activeColor: Theme.of(context).colorScheme.primary,
                        title: Text('${s.dayName}s: ${s.startTime} - ${s.endTime}'),
                        subtitle: Text('Timezone: ${s.timezone}'),
                        onChanged: (val) {
                          setState(() => _selectedSlot = val);
                        },
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Error loading slots: $err'),
            ),
            const SizedBox(height: AppSpacing.lg),

            ECButton(
              label: 'Hold & Confirm Booking',
              isLoading: _isBooking,
              onPressed: _selectedSlot != null ? _confirmBooking : null,
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Active Bookings Section
            Text(
              'My Upcoming Consultations',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppSpacing.md),

            bookingsAsync.when(
              data: (bookings) {
                final activeBookings = bookings.where((b) => b.status == 'confirmed').toList();

                if (activeBookings.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Text('No upcoming consultation bookings.'),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: activeBookings.length,
                  separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final b = activeBookings[index];
                    final isFree = b.isEligibleForFreeCancellation;

                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.calendar_today_rounded, size: 20, color: Colors.purple),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  b.mentorName,
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade100,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'CONFIRMED',
                                    style: TextStyle(
                                      color: Colors.green.shade900,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text('Session: ${DateFormat.yMMMd().add_jm().format(b.startTime.toLocal())} (${b.startTime.timeZoneName})'),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              isFree
                                  ? '✅ Free cancellation available (>=24h window)'
                                  : '⚠️ Late cancellation window (<24h window)',
                              style: TextStyle(
                                fontSize: 12,
                                color: isFree ? Colors.green.shade800 : Colors.amber.shade900,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),

                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.end,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    final startStr = b.startTime.toUtc().toIso8601String().replaceAll(RegExp(r'[-:]'), '').split('.')[0] + 'Z';
                                    final endStr = b.endTime.toUtc().toIso8601String().replaceAll(RegExp(r'[-:]'), '').split('.')[0] + 'Z';
                                    final gCalUrl = 'https://calendar.google.com/calendar/render?action=TEMPLATE&text=${Uri.encodeComponent('ElitesCircle Mentorship: ${b.mentorName}')}&dates=$startStr/$endStr&details=${Uri.encodeComponent('1-on-1 Spiritual Mentorship & Discipleship Session with ${b.mentorName} on ElitesCircle.\nJoin Live Room: https://elitescircle.web.app/student/recordings')}';
                                    final gCalUri = tryParseUri(gCalUrl);
                                    if (gCalUri == null) {
                                      if (context.mounted) {
                                        ECSnackbar.show(context, message: 'Invalid calendar link.', type: ECSnackbarType.error);
                                      }
                                      return;
                                    }
                                    try {
                                      final ok = await launchUrl(gCalUri, mode: LaunchMode.externalApplication);
                                      if (!ok && context.mounted) {
                                        ECSnackbar.show(context, message: 'Could not open calendar app.', type: ECSnackbarType.error);
                                      }
                                    } catch (e) {
                                      if (context.mounted) {
                                        ECSnackbar.show(context, message: 'Could not open calendar: $e', type: ECSnackbarType.error);
                                      }
                                    }
                                  },
                                  icon: const Icon(Icons.calendar_month_rounded, size: 16),
                                  label: const Text('Add to Calendar'),
                                ),
                                ElevatedButton.icon(
                                  onPressed: () async {
                                    final roomUrl = b.meetingUrl?.trim().isNotEmpty == true
                                        ? b.meetingUrl!.trim()
                                        : 'https://elitescircle.web.app/student/recordings';
                                    final uri = tryParseUri(roomUrl);
                                    if (uri == null) {
                                      if (context.mounted) {
                                        ECSnackbar.show(context, message: 'Invalid meeting link.', type: ECSnackbarType.error);
                                      }
                                      return;
                                    }
                                    try {
                                      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
                                      if (!ok && context.mounted) {
                                        ECSnackbar.show(context, message: 'Could not launch live room.', type: ECSnackbarType.error);
                                      }
                                    } catch (e) {
                                      if (context.mounted) {
                                        ECSnackbar.show(context, message: 'Could not join room: $e', type: ECSnackbarType.error);
                                      }
                                    }
                                  },
                                  icon: const Icon(Icons.headset_mic_rounded, size: 18),
                                  label: const Text('Join Voice Room'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Theme.of(context).colorScheme.primary,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () => _cancelBooking(b),
                                  icon: const Icon(Icons.cancel_outlined, size: 16, color: Colors.red),
                                  label: const Text('Cancel Session', style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Error loading bookings: $err'),
            ),
          ],
        ),
      ),
    );
  }
}
