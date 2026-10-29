import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';

/// Program Editor Screen — persists programs directly to Supabase `programs`.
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
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.program != null) {
      _titleController.text = (widget.program!['title'] as String?) ?? '';
      _descController.text = (widget.program!['description'] as String?) ?? '';
      _selectedType = (widget.program!['type'] as String?) ?? 'cohort';
      final cents =
          (widget.program!['price_cents'] ?? widget.program!['priceCents'] ?? 0)
              as int;
      _priceController.text = (cents / 100).toStringAsFixed(cents % 100 == 0 ? 0 : 2);
      final maxStu =
          widget.program!['max_students'] ?? widget.program!['maxStudents'];
      if (maxStu != null) {
        _maxStudentsController.text = maxStu.toString();
      } else {
        _maxStudentsController.text = '25';
      }
      final dur =
          widget.program!['duration_days'] ?? widget.program!['durationDays'];
      _durationController.text = (dur ?? 28).toString();
    } else {
      _priceController.text = '0';
      _maxStudentsController.text = '25';
      _durationController.text = '28';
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

  Future<void> _saveProgram({required String status}) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);

    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user == null) {
        throw Exception('Please sign in again to save your program.');
      }

      final priceVal = double.tryParse(_priceController.text.trim()) ?? 0;
      final priceCents = (priceVal * 100).round();
      final maxStudents = _selectedType == 'cohort'
          ? (int.tryParse(_maxStudentsController.text.trim()) ?? 25)
          : null;
      final durationDays = int.tryParse(_durationController.text.trim()) ?? 28;

      // Ensure mentor_profiles entry exists so FK constraint on programs.mentor_id succeeds
      try {
        final existingMentor = await client
            .from('mentor_profiles')
            .select('user_id, verification_status')
            .eq('user_id', user.id)
            .maybeSingle();
        if (existingMentor == null) {
          await client.from('mentor_profiles').insert({
            'user_id': user.id,
            'ministry_name':
                (user.userMetadata?['display_name'] as String?) ?? 'Kingdom Ministry',
          });
        }
      } catch (_) {
        // Ignore if RLS or already exists
      }

      final payload = <String, dynamic>{
        'mentor_id': user.id,
        'title': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'type': _selectedType,
        'price_cents': priceCents,
        'currency': 'USD',
        'status': status,
        'max_students': maxStudents,
        'duration_days': durationDays,
        if (status == 'published')
          'published_at': DateTime.now().toIso8601String(),
      };

      Map<String, dynamic> savedRow;
      final existingId = widget.program?['id'] as String?;
      if (existingId != null && !existingId.startsWith('p_')) {
        savedRow = await client
            .from('programs')
            .update(payload)
            .eq('id', existingId)
            .select()
            .single();
      } else {
        savedRow = await client
            .from('programs')
            .insert(payload)
            .select()
            .single();
      }

      if (!mounted) return;
      ECSnackbar.show(
        context,
        message: status == 'published'
            ? 'Program published and live in the Mentor Directory!'
            : 'Program draft saved to database!',
        type: ECSnackbarType.success,
      );
      Navigator.of(context).pop(savedRow);
    } on PostgrestException catch (e) {
      if (!mounted) return;
      // If unverified mentor tries to publish paid program, explain clearly and offer free or draft
      final msg = e.message.contains('Unverified mentors cannot publish paid programs')
          ? 'Paid programs require mentor verification. Set price to \$0 (Free) to publish immediately, or Save Draft while verification completes.'
          : e.message;
      ECSnackbar.show(
        context,
        message: msg,
        type: ECSnackbarType.error,
      );
    } catch (e) {
      if (!mounted) return;
      ECSnackbar.show(
        context,
        message: e.toString().replaceFirst('Exception: ', ''),
        type: ECSnackbarType.error,
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.program != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Program' : 'Create Mentorship Program'),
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
                    hint: 'e.g. Foundations of Prophetic Prayer & Leadership',
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'Title is required'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ECTextField(
                    controller: _descController,
                    label: 'Description & Curriculum Overview',
                    hint:
                        'Outline the mentorship goals, weekly audio fellowship rhythm, and scripture focus...',
                    maxLines: 5,
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'Description is required'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedType,
                    decoration: const InputDecoration(
                      labelText: 'Program Format',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'cohort',
                        child: Text('Group Cohort (Live Audio + Weekly Curriculum)'),
                      ),
                      DropdownMenuItem(
                        value: 'self_paced',
                        child: Text('Self-Paced (Audio & Study Guides)'),
                      ),
                      DropdownMenuItem(
                        value: 'one_on_one',
                        child: Text('1-on-1 Voice Mentorship & Counsel'),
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
                          label: 'Price (USD — 0 for Free)',
                          hint: '0',
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          prefixIcon: const Icon(Icons.attach_money_rounded),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Enter price (0 for free)';
                            }
                            final parsed = double.tryParse(val.trim());
                            if (parsed == null || parsed < 0) {
                              return 'Invalid price';
                            }
                            return null;
                          },
                        ),
                      ),
                      if (_selectedType == 'cohort') ...[
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: ECTextField(
                            controller: _maxStudentsController,
                            label: 'Max Disciples',
                            hint: '25',
                            keyboardType: TextInputType.number,
                            validator: (val) {
                              if (_selectedType == 'cohort') {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Required';
                                }
                                final parsed = int.tryParse(val.trim());
                                if (parsed == null || parsed <= 0) {
                                  return 'Invalid capacity';
                                }
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ECTextField(
                    controller: _durationController,
                    label: 'Duration (Days)',
                    hint: '28',
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      Expanded(
                        child: ECButton(
                          label: 'Save Draft',
                          variant: ECButtonVariant.secondary,
                          isLoading: _isSaving,
                          onPressed: _isSaving
                              ? null
                              : () => _saveProgram(status: 'draft'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: ECButton(
                          label: 'Publish Program',
                          icon: Icons.rocket_launch_rounded,
                          isLoading: _isSaving,
                          onPressed: _isSaving
                              ? null
                              : () => _saveProgram(status: 'published'),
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
