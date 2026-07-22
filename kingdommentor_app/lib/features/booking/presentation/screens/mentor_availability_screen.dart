import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/booking/providers/booking_provider.dart';
import 'package:go_router/go_router.dart';

class MentorAvailabilityScreen extends ConsumerStatefulWidget {
  const MentorAvailabilityScreen({super.key});

  @override
  ConsumerState<MentorAvailabilityScreen> createState() => _MentorAvailabilityScreenState();
}

class _MentorAvailabilityScreenState extends ConsumerState<MentorAvailabilityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _feeController = TextEditingController(text: '50.00');
  int _selectedDay = 1; // Monday
  bool _isSaving = false;

  @override
  void dispose() {
    _feeController.dispose();
    super.dispose();
  }

  Future<void> _saveSchedule() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() => _isSaving = true);

    try {
      final repo = ref.read(bookingRepositoryProvider);
      await repo.saveMentorAvailability(
        mentorId: user.id,
        dayOfWeek: _selectedDay,
        startTimeUtc: '14:00:00',
        endTimeUtc: '18:00:00',
        consultationFee: double.parse(_feeController.text.trim()),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Weekly consultation availability saved!'), backgroundColor: AppTheme.successGreen),
        );
        ref.refresh(mentorAvailabilityProvider(user.id));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final availAsync = user != null ? ref.watch(mentorAvailabilityProvider(user.id)) : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Consultation Hours Setup'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/profile'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Container(
            constraints: BoxConstraints(maxWidth: isDesktop ? 800 : 500),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Setup Weekly Recurring Availability', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryGold)),
                  const SizedBox(height: 8),
                  Text('Set your active days, hours, and consultation fee. Times are stored in UTC and converted automatically for disciples worldwide.', style: GoogleFonts.inter(color: AppTheme.textMuted)),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownButtonFormField<int>(
                            value: _selectedDay,
                            decoration: const InputDecoration(labelText: 'Day of Week'),
                            dropdownColor: AppTheme.cardNavy,
                            items: const [
                              DropdownMenuItem(value: 1, child: Text('Monday')),
                              DropdownMenuItem(value: 2, child: Text('Tuesday')),
                              DropdownMenuItem(value: 3, child: Text('Wednesday')),
                              DropdownMenuItem(value: 4, child: Text('Thursday')),
                              DropdownMenuItem(value: 5, child: Text('Friday')),
                              DropdownMenuItem(value: 6, child: Text('Saturday')),
                              DropdownMenuItem(value: 7, child: Text('Sunday')),
                            ],
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedDay = val);
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _feeController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Consultation Fee (USD)', hintText: '0 = Free Consultation'),
                            validator: (val) => (val == null || double.tryParse(val) == null) ? 'Enter valid fee' : null,
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: _isSaving ? null : _saveSchedule,
                            child: _isSaving
                                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                                : const Text('Save Availability Window'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (availAsync != null) ...[
                    Text('Active Configured Schedules', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    availAsync.when(
                      data: (list) {
                        if (list.isEmpty) return const Card(child: Padding(padding: EdgeInsets.all(20), child: Text('No active schedules configured yet.')));
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: list.length,
                          itemBuilder: (context, index) {
                            final item = list[index];
                            return Card(
                              child: ListTile(
                                leading: const Icon(Icons.calendar_month, color: AppTheme.primaryGold),
                                title: Text('Day ${item.dayOfWeek} · ${item.startTimeUtc} - ${item.endTimeUtc} UTC'),
                                subtitle: Text('Fee: \$${item.consultationFee.toStringAsFixed(2)} · Slot: ${item.slotDurationMinutes} mins'),
                              ),
                            );
                          },
                        );
                      },
                      loading: () => const CircularProgressIndicator(),
                      error: (err, _) => Text('Error loading availability: $err'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
