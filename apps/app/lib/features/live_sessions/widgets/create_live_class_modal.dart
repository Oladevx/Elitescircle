import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';

/// 2026 White-Labeled Mentor "Create Live Class" Modal — Supports Jitsi, Google Meet & Zoom.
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
  final _titleController = TextEditingController(text: 'Christian Leadership & Faithful Stewardship');
  final _descriptionController = TextEditingController(text: 'Live interactive Q&A and small-group teaching session for the cohort.');
  final _customUrlController = TextEditingController();
  
  String _selectedCohort = 'Leadership Circle 2026';
  String _selectedProvider = '⚡ Jitsi Audio Room (Zero Setup)';
  bool _isInstantLaunch = true;
  bool _isSubmitting = false;

  final List<String> _providers = [
    '⚡ Jitsi Audio Room (Zero Setup)',
    'Google Meet',
    'Zoom Audio',
  ];

  final List<String> _availableCohorts = [
    'Leadership Circle 2026',
    'Faithful Stewardship & Work',
    'Christian Ethics & Discipleship',
    'Global Mentorship Circle',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _customUrlController.dispose();
    super.dispose();
  }

  Future<void> _createAndLaunchClass() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ECSnackbar.show(context, message: 'Please enter a valid session title', type: ECSnackbarType.error);
      return;
    }

    if (!_selectedProvider.contains('Jitsi Meet') && _customUrlController.text.trim().isEmpty) {
      ECSnackbar.show(context, message: 'Please enter your $_selectedProvider link', type: ECSnackbarType.error);
      return;
    }

    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 900));

    if (mounted) {
      setState(() => _isSubmitting = false);
      Navigator.of(context).pop();
      ECSnackbar.show(
        context,
        message: '$_selectedProvider Session Created! Notification sent to $_selectedCohort.',
        type: ECSnackbarType.success,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF120E22) : Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 40, offset: const Offset(0, 16)),
          ],
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(gradient: AppGradients.royalPurple, borderRadius: BorderRadius.circular(AppRadius.md)),
                    child: const Icon(Icons.record_voice_over_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Create Audio Session', style: GoogleFonts.fraunces(fontSize: 18, fontWeight: FontWeight.w800, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                        Text('Broadcast live audio fellowship to your cohort', style: GoogleFonts.manrope(fontSize: 12, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Title
              ECTextField(
                controller: _titleController,
                label: 'Session Title',
                hint: 'e.g. Biblical Stewardship & Generosity',
              ),
              const SizedBox(height: 14),

              // Audio Platform Provider Selector
              Text('Audio Room Provider', style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _providers.map((p) {
                    final isSelected = p == _selectedProvider;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(p, style: GoogleFonts.manrope(fontSize: 11, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500)),
                        selected: isSelected,
                        selectedColor: primary,
                        labelStyle: TextStyle(color: isSelected ? Colors.white : (isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                        onSelected: (_) => setState(() => _selectedProvider = p),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),

              // Custom URL Field if Google Meet or Zoom selected
              if (!_selectedProvider.contains('Jitsi Meet')) ...[
                ECTextField(
                  controller: _customUrlController,
                  label: '$_selectedProvider Room Link',
                  hint: _selectedProvider == 'Google Meet'
                      ? 'https://meet.google.com/xyz-abc-123'
                      : 'https://zoom.us/j/123456789',
                ),
                const SizedBox(height: 14),
              ],

              // Description
              ECTextField(
                controller: _descriptionController,
                label: 'Session Description / Agenda',
                hint: 'Brief summary of what will be discussed...',
                maxLines: 2,
              ),
              const SizedBox(height: 14),

              // Cohort Selector
              Text('Target Cohort', style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCohort,
                    isExpanded: true,
                    dropdownColor: isDark ? const Color(0xFF1A1430) : Colors.white,
                    style: GoogleFonts.manrope(fontSize: 13, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
                    items: _availableCohorts.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCohort = val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Instant launch toggle
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: isDark ? 0.12 : 0.06),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: primary.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.bolt_rounded, color: primary, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Instant Launch Mode', style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                          Text('Notify cohort members immediately', style: GoogleFonts.manrope(fontSize: 11, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                        ],
                      ),
                    ),
                    Switch(
                      value: _isInstantLaunch,
                      activeColor: primary,
                      onChanged: (v) => setState(() => _isInstantLaunch = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Submit button
              ECButton(
                label: _isInstantLaunch ? 'Launch Session Now' : 'Schedule Session',
                icon: _isInstantLaunch ? Icons.play_arrow_rounded : Icons.calendar_month_rounded,
                isLoading: _isSubmitting,
                onPressed: _createAndLaunchClass,
                fullWidth: true,
                size: ECButtonSize.large,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
