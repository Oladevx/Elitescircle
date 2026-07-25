import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_badge.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_glass_card.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_snackbar.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_text_field.dart';

/// 2026 White-Labeled Mentor "Create Live Class" Dialog
class CreateLiveClassModal extends StatefulWidget {
  const CreateLiveClassModal({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => const CreateLiveClassModal(),
    );
  }

  @override
  State<CreateLiveClassModal> createState() => _CreateLiveClassModalState();
}

class _CreateLiveClassModalState extends State<CreateLiveClassModal> {
  final _titleController = TextEditingController(text: 'Executive Leadership & Marketplace Anointing');
  final _descriptionController = TextEditingController(text: 'Live interactive Q&A and breakout strategy session for Cohort A.');
  String _selectedCohort = 'Executive Mastermind 2026';
  bool _isInstantLaunch = true;
  bool _isSubmitting = false;

  final List<String> _availableCohorts = [
    'Executive Mastermind 2026',
    'Kingdom Marketplace Leadership',
    'Prophetic Stewardship & Ethics',
    'Global Mentorship Circle',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _createAndLaunchClass() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ECSnackbar.show(context, message: 'Please enter a valid session title', type: ECSnackbarType.error);
      return;
    }

    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 1200));

    if (mounted) {
      setState(() => _isSubmitting = false);
      Navigator.of(context).pop();

      ECSnackbar.show(
        context,
        message: '⚡ Executive Live Studio Launched! Inviting enrolled students in $_selectedCohort...',
        type: ECSnackbarType.success,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const emeraldColor = Color(0xFF10B981);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(AppSpacing.md),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520),
        child: ECGlassCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: emeraldColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: const Icon(Icons.video_call_rounded, color: emeraldColor, size: 22),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Create Live Class',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const ECBadge(label: 'MENTOR STUDIO', variant: ECBadgeVariant.success),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // ── Inputs ──────────────────────────────────────────
              ECTextField(
                controller: _titleController,
                label: 'Class / Session Title',
                hint: 'e.g. Kingdom Marketplace Strategy Q&A',
              ),
              const SizedBox(height: AppSpacing.md),

              Text('Target Cohort / Student Group:', style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.3)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCohort,
                    isExpanded: true,
                    items: _availableCohorts.map((cohort) {
                      return DropdownMenuItem<String>(
                        value: cohort,
                        child: Text(cohort, style: const TextStyle(fontSize: 14)),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCohort = val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              ECTextField(
                controller: _descriptionController,
                label: 'Session Agenda & Notes',
                maxLines: 2,
                hint: 'What will students learn in this session?',
              ),
              const SizedBox(height: AppSpacing.md),

              // ── Launch Option Toggle ────────────────────────────
              Row(
                children: [
                  Switch(
                    value: _isInstantLaunch,
                    activeColor: emeraldColor,
                    onChanged: (val) => setState(() => _isInstantLaunch = val),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isInstantLaunch ? 'Launch Broadcast Immediately' : 'Schedule for Later',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      Text(
                        _isInstantLaunch ? 'Opens HD video studio and alerts students now' : 'Adds to cohort calendar and sends email reminders',
                        style: theme.textTheme.bodySmall?.copyWith(fontSize: 11, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // ── Action Buttons ──────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: ECButton(
                      label: 'Cancel',
                      variant: ECButtonVariant.ghost,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    flex: 2,
                    child: ECButton(
                      label: _isInstantLaunch ? 'Host & Launch Studio' : 'Schedule Class',
                      icon: Icons.podcasts_rounded,
                      isLoading: _isSubmitting,
                      onPressed: _createAndLaunchClass,
                    ),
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
