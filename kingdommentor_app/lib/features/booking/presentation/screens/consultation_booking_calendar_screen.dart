import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/booking/providers/booking_provider.dart';
import 'package:go_router/go_router.dart';

class ConsultationBookingCalendarScreen extends ConsumerStatefulWidget {
  final String mentorId;

  const ConsultationBookingCalendarScreen({super.key, required this.mentorId});

  @override
  ConsumerState<ConsultationBookingCalendarScreen> createState() => _ConsultationBookingCalendarScreenState();
}

class _ConsultationBookingCalendarScreenState extends ConsumerState<ConsultationBookingCalendarScreen> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  bool _isHolding = false;

  Future<void> _holdSlot(DateTime startTime, DateTime endTime) async {
    setState(() => _isHolding = true);

    try {
      final repo = ref.read(bookingRepositoryProvider);
      final res = await repo.holdConsultationSlot(
        mentorId: widget.mentorId,
        startTime: startTime,
        endTime: endTime,
        studentNotes: '1-on-1 Spiritual Guidance & Prayer',
      );

      if (res['success'] == true) {
        final fee = (res['fee_amount'] as num?)?.toDouble() ?? 0.0;
        final bookingId = res['booking_id'] as String;

        if (mounted) {
          if (fee > 0) {
            context.go('/checkout', extra: {
              'programId': bookingId,
              'price': fee,
              'title': '1-on-1 Pastoral Consultation',
            });
          } else {
            await repo.confirmConsultationPayment(bookingId, null);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Consultation booked & confirmed!'), backgroundColor: AppTheme.successGreen),
              );
              context.go('/profile');
            }
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(res['error'] ?? 'Slot reservation failed'), backgroundColor: AppTheme.errorRed),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    } finally {
      if (mounted) setState(() => _isHolding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(title: const Text('Book 1-on-1 Consultation')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: BoxConstraints(maxWidth: isDesktop ? 750 : 450),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Select Consultation Slot', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryGold)),
                    const SizedBox(height: 8),
                    Text('Slots are automatically converted from UTC to your device\'s local timezone.', style: GoogleFonts.inter(color: AppTheme.textMuted)),
                    const SizedBox(height: 24),
                    ListTile(
                      tileColor: AppTheme.surfaceNavy,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      leading: const Icon(Icons.calendar_today, color: AppTheme.primaryGold),
                      title: Text('Date: ${_selectedDate.toIso8601String().split("T")[0]}'),
                      trailing: const Icon(Icons.arrow_drop_down),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 30)),
                        );
                        if (picked != null) setState(() => _selectedDate = picked);
                      },
                    ),
                    const SizedBox(height: 24),
                    Text('Available Time Slots', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _buildTimeSlotGrid(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeSlotGrid() {
    // Generate 3 sample time slots for selected date
    final slot1Start = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, 14, 0);
    final slot1End = slot1Start.add(const Duration(hours: 1));

    final slot2Start = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, 15, 30);
    final slot2End = slot2Start.add(const Duration(hours: 1));

    final slots = [
      {'start': slot1Start, 'end': slot1End, 'label': '2:00 PM - 3:00 PM'},
      {'start': slot2Start, 'end': slot2End, 'label': '3:30 PM - 4:30 PM'},
    ];

    return Column(
      children: slots.map((slot) {
        final start = slot['start'] as DateTime;
        final end = slot['end'] as DateTime;
        final label = slot['label'] as String;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          color: AppTheme.surfaceNavy,
          child: ListTile(
            leading: const Icon(Icons.access_time, color: AppTheme.primaryGold),
            title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('10-Minute Hold Reservation'),
            trailing: ElevatedButton(
              onPressed: _isHolding ? null : () => _holdSlot(start, end),
              child: _isHolding
                  ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                  : const Text('Reserve Slot'),
            ),
          ),
        );
      }).toList(),
    );
  }
}
