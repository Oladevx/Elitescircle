import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/programs/models/mentorship_program.dart';
import 'package:kingdommentor_app/features/programs/providers/program_provider.dart';
import 'package:go_router/go_router.dart';

class MentorProgramBuilderScreen extends ConsumerStatefulWidget {
  final MentorshipProgram? programToEdit;

  const MentorProgramBuilderScreen({super.key, this.programToEdit});

  @override
  ConsumerState<MentorProgramBuilderScreen> createState() => _MentorProgramBuilderScreenState();
}

class _MentorProgramBuilderScreenState extends ConsumerState<MentorProgramBuilderScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _maxStudentsController;
  late TextEditingController _durationWeeksController;

  ProgramType _programType = ProgramType.free;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.programToEdit?.title ?? '');
    _descriptionController = TextEditingController(text: widget.programToEdit?.description ?? '');
    _priceController = TextEditingController(text: widget.programToEdit?.price.toString() ?? '0');
    _maxStudentsController = TextEditingController(text: widget.programToEdit?.maxStudents.toString() ?? '0');
    _durationWeeksController = TextEditingController(text: widget.programToEdit?.durationWeeks.toString() ?? '4');
    _programType = widget.programToEdit?.programType ?? ProgramType.free;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _maxStudentsController.dispose();
    _durationWeeksController.dispose();
    super.dispose();
  }

  Future<void> _saveProgram() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final repo = ref.read(programRepositoryProvider);
      final programId = await repo.createOrUpdateProgram(
        programId: widget.programToEdit?.id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        programType: _programType,
        price: double.parse(_priceController.text.trim()),
        maxStudents: int.parse(_maxStudentsController.text.trim()),
        durationWeeks: int.parse(_durationWeeksController.text.trim()),
        weeklySchedule: {'day': 'Tuesday', 'time': '19:00'},
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mentorship Program draft saved successfully!'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
        ref.invalidate(publishedProgramsProvider);
        ref.invalidate(mentorProgramsProvider);
        context.go('/cohort/$programId');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save program: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.programToEdit != null ? 'Edit Mentorship Program' : 'Create Mentorship Program'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/profile'),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: BoxConstraints(maxWidth: isDesktop ? 800 : 500),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Program Specification Builder',
                        style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryGold),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Program Title',
                          hintText: 'e.g. 8-Week Apostolic Leadership & Intercession Cohort',
                        ),
                        validator: (val) => (val == null || val.trim().isEmpty) ? 'Title is required' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          labelText: 'Detailed Program Description & Learning Outcomes',
                        ),
                        validator: (val) => (val == null || val.trim().length < 30) ? 'Provide at least 30 chars description' : null,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<ProgramType>(
                        value: _programType,
                        decoration: const InputDecoration(labelText: 'Program Billing Type'),
                        dropdownColor: AppTheme.cardNavy,
                        items: ProgramType.values.map((type) {
                          return DropdownMenuItem(value: type, child: Text(type.displayName));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _programType = val);
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _priceController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Price (USD)'),
                              validator: (val) => (val == null || double.tryParse(val) == null) ? 'Enter valid price' : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _maxStudentsController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Max Student Capacity',
                                hintText: '0 = Unlimited',
                              ),
                              validator: (val) => (val == null || int.tryParse(val) == null) ? 'Enter number' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _durationWeeksController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Duration (Weeks)'),
                        validator: (val) => (val == null || int.tryParse(val) == null) ? 'Enter weeks' : null,
                      ),
                      const SizedBox(height: 28),
                      ElevatedButton(
                        onPressed: _isSubmitting ? null : _saveProgram,
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                              )
                            : const Text('Save Program Draft'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
