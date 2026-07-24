import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/core/utils/timezone_utils.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_snackbar.dart';
import 'package:kingdom_mentor_app/shared/widgets/km_text_field.dart';

/// Cohort Schedule Editor Modal (Loop 11)
class CohortScheduleEditorModal extends StatefulWidget {
  const CohortScheduleEditorModal({
    this.existingSchedule,
    super.key,
  });

  final Map<String, dynamic>? existingSchedule;

  @override
  State<CohortScheduleEditorModal> createState() =>
      _CohortScheduleEditorModalState();
}

class _CohortScheduleEditorModalState
    extends State<CohortScheduleEditorModal> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _startDateController = TextEditingController();
  final _durationWeeksController = TextEditingController();
  final _startTimeController = TextEditingController();
  final _endTimeController = TextEditingController();
  final _capacityController = TextEditingController();

  int _selectedDayOfWeek = 1; // 1=Monday
  String _selectedTimezone = 'Africa/Lagos';

  @override
  void initState() {
    super.initState();
    if (widget.existingSchedule != null) {
      _nameController.text = widget.existingSchedule!['cohortName'] as String;
      _startDateController.text = widget.existingSchedule!['startDate'] as String;
      _durationWeeksController.text = '8';
      _startTimeController.text = widget.existingSchedule!['meetingStartTime'] as String;
      _endTimeController.text = widget.existingSchedule!['meetingEndTime'] as String;
      _capacityController.text = widget.existingSchedule!['maxCapacity'].toString();
      _selectedDayOfWeek = widget.existingSchedule!['meetingDayOfWeek'] as int;
      _selectedTimezone = widget.existingSchedule!['timezone'] as String;
    } else {
      _startDateController.text = DateTime.now().toIso8601String().split('T')[0];
      _durationWeeksController.text = '8';
      _startTimeController.text = '19:00';
      _endTimeController.text = '20:30';
      _capacityController.text = '25';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _startDateController.dispose();
    _durationWeeksController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      final weeks = int.tryParse(_durationWeeksController.text.trim()) ?? 8;
      final endDate = TimezoneUtils.computeEndDate(
        _startDateController.text.trim(),
        weeks,
      );

      final result = {
        'cohortName': _nameController.text.trim(),
        'startDate': _startDateController.text.trim(),
        'endDate': endDate,
        'durationWeeks': weeks,
        'meetingDayOfWeek': _selectedDayOfWeek,
        'meetingStartTime': _startTimeController.text.trim(),
        'meetingEndTime': _endTimeController.text.trim(),
        'timezone': _selectedTimezone,
        'maxCapacity': int.tryParse(_capacityController.text.trim()) ?? 25,
      };

      KMSnackbar.show(context, message: 'Cohort schedule saved!');
      Navigator.of(context).pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.existingSchedule != null ? 'Edit Cohort Schedule' : 'Add Cohort Schedule',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppSpacing.md),
              KMTextField(
                controller: _nameController,
                label: 'Cohort Name',
                hint: 'e.g. Fall 2026 Cohort',
                validator: (val) => val == null || val.trim().isEmpty ? 'Name required' : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: KMTextField(
                      controller: _startDateController,
                      label: 'Start Date (YYYY-MM-DD)',
                      hint: '2026-09-01',
                      validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: KMTextField(
                      controller: _durationWeeksController,
                      label: 'Duration (Weeks)',
                      hint: '8',
                      keyboardType: TextInputType.number,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<int>(
                initialValue: _selectedDayOfWeek,
                decoration: const InputDecoration(labelText: 'Weekly Meeting Day'),
                items: TimezoneUtils.dayNames.entries
                    .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedDayOfWeek = val);
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: KMTextField(
                      controller: _startTimeController,
                      label: 'Start Time (24hr)',
                      hint: '19:00',
                      validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: KMTextField(
                      controller: _endTimeController,
                      label: 'End Time (24hr)',
                      hint: '20:30',
                      validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                initialValue: _selectedTimezone,
                decoration: const InputDecoration(labelText: 'Mentor Timezone'),
                items: const [
                  DropdownMenuItem(value: 'Africa/Lagos', child: Text('Africa/Lagos (WAT, GMT+1)')),
                  DropdownMenuItem(value: 'America/New_York', child: Text('America/New_York (EST/EDT)')),
                  DropdownMenuItem(value: 'Europe/London', child: Text('Europe/London (GMT/BST)')),
                  DropdownMenuItem(value: 'UTC', child: Text('UTC (Coordinated Universal Time)')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedTimezone = val);
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  KMButton(
                    label: 'Cancel',
                    variant: KMButtonVariant.ghost,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  KMButton(
                    label: 'Save Cohort Schedule',
                    onPressed: _save,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
