import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/booking/models/availability_slot.dart';
import 'package:elites_circle_app/features/booking/repositories/booking_repository.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';

final mentorAvailabilitySlotsProvider =
    FutureProvider.family<List<AvailabilitySlot>, String>(
        (ref, mentorId) async {
  final repo = BookingRepository();
  return repo.fetchMentorSlots(mentorId);
});

class MentorAvailabilityScreen extends ConsumerStatefulWidget {
  const MentorAvailabilityScreen({
    this.mentorId = 'mentor-1',
    super.key,
  });

  final String mentorId;

  @override
  ConsumerState<MentorAvailabilityScreen> createState() =>
      _MentorAvailabilityScreenState();
}

class _MentorAvailabilityScreenState
    extends ConsumerState<MentorAvailabilityScreen> {
  int _selectedDay = 1; // Mon
  final _startTimeController = TextEditingController(text: '10:00');
  final _endTimeController = TextEditingController(text: '11:00');
  String _selectedTimezone = 'America/New_York (UTC-5)';
  bool _isSubmitting = false;

  final List<String> _timezones = [
    'America/New_York (UTC-5)',
    'America/Los_Angeles (UTC-8)',
    'Europe/London (UTC+0)',
    'Africa/Lagos (UTC+1)',
    'Asia/Singapore (UTC+8)',
    'UTC',
  ];

  @override
  void dispose() {
    _startTimeController.dispose();
    _endTimeController.dispose();
    super.dispose();
  }

  Future<void> _addSlot() async {
    setState(() => _isSubmitting = true);

    try {
      final repo = BookingRepository();
      await repo.createAvailabilitySlot(
        dayOfWeek: _selectedDay,
        startTime: _startTimeController.text.trim(),
        endTime: _endTimeController.text.trim(),
        timezone: _selectedTimezone,
      );

      ref.invalidate(mentorAvailabilitySlotsProvider(widget.mentorId));
      if (mounted) {
        ECSnackbar.show(context, message: 'Recurring availability slot added!');
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context,
            message: 'Failed to add slot: $e', type: ECSnackbarType.error);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final slotsAsync =
        ref.watch(mentorAvailabilitySlotsProvider(widget.mentorId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Consultation Availability Manager'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref
                .invalidate(mentorAvailabilitySlotsProvider(widget.mentorId)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.event_available_rounded,
                    size: 28, color: Colors.purple),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Recurring Consultation Slots',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Expose recurring weekly consultation slots for your mentees with explicit IANA timezone handling.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Slot Creation Card
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                side: BorderSide(
                  color: Theme.of(context)
                      .colorScheme
                      .outlineVariant
                      .withValues(alpha: 0.5),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add New Availability Window',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Day of Week Dropdown
                    DropdownButtonFormField<int>(
                      value: _selectedDay,
                      decoration:
                          const InputDecoration(labelText: 'Day of Week'),
                      items: const [
                        DropdownMenuItem(value: 0, child: Text('Sunday')),
                        DropdownMenuItem(value: 1, child: Text('Monday')),
                        DropdownMenuItem(value: 2, child: Text('Tuesday')),
                        DropdownMenuItem(value: 3, child: Text('Wednesday')),
                        DropdownMenuItem(value: 4, child: Text('Thursday')),
                        DropdownMenuItem(value: 5, child: Text('Friday')),
                        DropdownMenuItem(value: 6, child: Text('Saturday')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedDay = val);
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),

                    Row(
                      children: [
                        Expanded(
                          child: ECTextField(
                            controller: _startTimeController,
                            label: 'Start Time',
                            hint: '10:00',
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: ECTextField(
                            controller: _endTimeController,
                            label: 'End Time',
                            hint: '11:00',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Explicit Timezone Selection
                    DropdownButtonFormField<String>(
                      value: _selectedTimezone,
                      decoration: const InputDecoration(labelText: 'Timezone'),
                      items: _timezones.map((tz) {
                        return DropdownMenuItem(value: tz, child: Text(tz));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null)
                          setState(() => _selectedTimezone = val);
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    ECButton(
                      label: 'Save Availability Slot',
                      isLoading: _isSubmitting,
                      onPressed: _addSlot,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            Text(
              'Active Weekly Availability',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppSpacing.md),

            slotsAsync.when(
              data: (slots) {
                if (slots.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Text('No active availability slots configured yet.'),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: slots.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final s = slots[index];
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        side: BorderSide(
                          color: Theme.of(context)
                              .colorScheme
                              .outlineVariant
                              .withValues(alpha: 0.3),
                        ),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.purple.shade100,
                          child: Text(
                            s.dayName.substring(0, 2),
                            style: TextStyle(
                              color: Colors.purple.shade900,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                            '${s.dayName}s: ${s.startTime} - ${s.endTime}'),
                        subtitle: Text(
                            'Timezone: ${s.timezone} • ${s.slotDurationMinutes} mins'),
                        trailing: const Icon(Icons.check_circle_rounded,
                            color: Colors.green),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Error loading slots: $err'),
            ),
          ],
        ),
      ),
    );
  }
}
