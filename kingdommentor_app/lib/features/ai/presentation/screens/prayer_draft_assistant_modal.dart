import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/ai/providers/ai_provider.dart';

class PrayerDraftAssistantModal extends ConsumerStatefulWidget {
  const PrayerDraftAssistantModal({super.key});

  @override
  ConsumerState<PrayerDraftAssistantModal> createState() => _PrayerDraftAssistantModalState();
}

class _PrayerDraftAssistantModalState extends ConsumerState<PrayerDraftAssistantModal> {
  final _topicController = TextEditingController();
  bool _isGenerating = false;
  Map<String, dynamic>? _generatedPrayer;

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    if (_topicController.text.trim().isEmpty) return;
    setState(() => _isGenerating = true);

    try {
      final repo = ref.read(aiRepositoryProvider);
      final res = await repo.draftPrayer(_topicController.text.trim(), 'general');
      setState(() => _generatedPrayer = res);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome, color: AppTheme.primaryGold),
                const SizedBox(width: 12),
                Text('AI Prayer Draft Helper', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primaryGold)),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _topicController,
              decoration: const InputDecoration(labelText: 'Topic or Prayer Focus (e.g. Breakthrough in family & health)'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isGenerating ? null : _generate,
              child: _isGenerating
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                  : const Text('Draft Scripture-Filled Prayer'),
            ),
            if (_generatedPrayer != null) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppTheme.surfaceNavy, borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_generatedPrayer!['title'] ?? 'Prayer Draft', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(_generatedPrayer!['draftText'] ?? '', style: GoogleFonts.inter(height: 1.5, color: AppTheme.textLight)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
