import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_snackbar.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_text_field.dart';

/// Program Editor Screen (Loop 10)
class ProgramEditorScreen extends StatefulWidget {
  const ProgramEditorScreen({
    this.program,
    super.key,
  });

  final Map<String, dynamic>? program;

  @override
  State<ProgramEditorScreen> createState() => _ProgramEditorScreenState();
}

class _ProgramEditorScreenState extends State<ProgramEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _maxStudentsController = TextEditingController();
  final _durationController = TextEditingController();

  String _selectedType = 'cohort'; // 'cohort' | 'self_paced' | 'one_on_one'

  @override
  void initState() {
    super.initState();
    if (widget.program != null) {
      _titleController.text = widget.program!['title'] as String;
      _descController.text = widget.program!['description'] as String;
      _selectedType = widget.program!['type'] as String;
      final cents = widget.program!['priceCents'] as int;
      _priceController.text = (cents / 100).toString();
      if (widget.program!['maxStudents'] != null) {
        _maxStudentsController.text = widget.program!['maxStudents'].toString();
      }
    } else {
      _priceController.text = '0';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _maxStudentsController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  void _saveDraft() {
    if (_formKey.currentState?.validate() ?? false) {
      final priceVal = double.tryParse(_priceController.text.trim()) ?? 0;
      final priceCents = (priceVal * 100).round();

      final newProgram = {
        'id': widget.program?['id'] ?? 'p_${DateTime.now().millisecondsSinceEpoch}',
        'title': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'type': _selectedType,
        'priceCents': priceCents,
        'currency': 'USD',
        'status': 'draft',
        'maxStudents': _selectedType == 'cohort'
            ? int.tryParse(_maxStudentsController.text.trim()) ?? 20
            : null,
        'enrolledCount': widget.program?['enrolledCount'] ?? 0,
      };

      ECSnackbar.show(
        context,
        message: 'Program draft saved!',
        type: ECSnackbarType.success,
      );
      Navigator.of(context).pop(newProgram);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.program != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Program' : 'Create Program Listing'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ECTextField(
                    controller: _titleController,
                    label: 'Program Title',
                    hint: 'e.g. Pastoral Leadership Cohort',
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'Title is required'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ECTextField(
                    controller: _descController,
                    label: 'Description & Curriculum Overview',
                    hint: 'Outline the mentorship goals, weekly commitments, and who this program is for...',
                    maxLines: 5,
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'Description is required'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedType,
                    decoration: const InputDecoration(
                      labelText: 'Program Type',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'cohort',
                        child: Text('Group Cohort (Live + Weekly Schedule)'),
                      ),
                      DropdownMenuItem(
                        value: 'self_paced',
                        child: Text('Self-Paced (Curriculum Downloads)'),
                      ),
                      DropdownMenuItem(
                        value: 'one_on_one',
                        child: Text('1-on-1 Consultation & Coaching'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedType = val);
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: ECTextField(
                          controller: _priceController,
                          label: 'Price (USD)',
                          hint: '0.00 for free',
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          prefixIcon: const Icon(Icons.attach_money_rounded),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Enter price';
                            final parsed = double.tryParse(val.trim());
                            if (parsed == null || parsed < 0) return 'Invalid price';
                            return null;
                          },
                        ),
                      ),
                      if (_selectedType == 'cohort') ...[
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: ECTextField(
                            controller: _maxStudentsController,
                            label: 'Max Students Capacity',
                            hint: 'e.g. 25',
                            keyboardType: TextInputType.number,
                            validator: (val) {
                              if (_selectedType == 'cohort') {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Max students required for cohorts';
                                }
                                final parsed = int.tryParse(val.trim());
                                if (parsed == null || parsed <= 0) return 'Invalid capacity';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      Expanded(
                        child: ECButton(
                          label: 'Save Draft',
                          variant: ECButtonVariant.secondary,
                          onPressed: _saveDraft,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: ECButton(
                          label: 'Publish Program',
                          onPressed: () {
                            if (_formKey.currentState?.validate() ?? false) {
                              _saveDraft();
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
