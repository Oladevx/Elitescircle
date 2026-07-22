import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/prayer/models/prayer_request.dart';
import 'package:kingdommentor_app/features/prayer/providers/prayer_provider.dart';

class SubmitPrayerModal extends ConsumerStatefulWidget {
  const SubmitPrayerModal({super.key});

  @override
  ConsumerState<SubmitPrayerModal> createState() => _SubmitPrayerModalState();
}

class _SubmitPrayerModalState extends ConsumerState<SubmitPrayerModal> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  PrayerCategory _category = PrayerCategory.general;
  RequestKind _kind = RequestKind.prayerRequest;
  bool _isAnonymous = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    try {
      final repo = ref.read(prayerRepositoryProvider);
      await repo.submitPrayerRequest(
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        category: _category,
        visibility: _isAnonymous ? PrayerVisibility.anonymousPublic : PrayerVisibility.publicRoom,
        isAnonymous: _isAnonymous,
        requestKind: _kind,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_kind == RequestKind.praiseReport ? 'Praise Testimony shared on Altar!' : 'Prayer Request submitted to Altar!'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.cardNavy,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 550),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _kind == RequestKind.praiseReport ? 'Share Praise Testimony' : 'Submit Prayer Request',
                style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primaryGold),
              ),
              const SizedBox(height: 16),
              SegmentedButton<RequestKind>(
                segments: const [
                  ButtonSegment(value: RequestKind.prayerRequest, label: Text('Prayer Request'), icon: Icon(Icons.front_hand)),
                  ButtonSegment(value: RequestKind.praiseReport, label: Text('Praise Testimony'), icon: Icon(Icons.stars)),
                ],
                selected: {_kind},
                onSelectionChanged: (val) => setState(() => _kind = val.first),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<PrayerCategory>(
                value: _category,
                decoration: const InputDecoration(labelText: 'Prayer Category'),
                dropdownColor: AppTheme.cardNavy,
                items: PrayerCategory.values.map((cat) {
                  return DropdownMenuItem(value: cat, child: Text(cat.displayName));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _category = val);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title / Subject'),
                validator: (val) => (val == null || val.trim().isEmpty) ? 'Title required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contentController,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Prayer detail or praise testimony text...'),
                validator: (val) => (val == null || val.trim().isEmpty) ? 'Detail required' : null,
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                value: _isAnonymous,
                activeColor: AppTheme.primaryGold,
                title: const Text('Submit Anonymously (DB Privacy Protected)', style: TextStyle(fontSize: 14)),
                subtitle: const Text('Your profile identity will be masked as NULL at database layer.', style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                onChanged: (val) => setState(() => _isAnonymous = val),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                    : const Text('Submit to Altar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
