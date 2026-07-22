import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/learning/models/quiz.dart';
import 'package:kingdommentor_app/features/learning/providers/learning_provider.dart';

class QuizPlayerWidget extends ConsumerStatefulWidget {
  final Quiz quiz;

  const QuizPlayerWidget({super.key, required this.quiz});

  @override
  ConsumerState<QuizPlayerWidget> createState() => _QuizPlayerWidgetState();
}

class _QuizPlayerWidgetState extends ConsumerState<QuizPlayerWidget> {
  final Map<String, String> _selectedAnswers = {};
  bool _isSubmitting = false;
  Map<String, dynamic>? _result;

  Future<void> _submitQuiz() async {
    if (_selectedAnswers.length < widget.quiz.questions.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please answer all questions before submitting.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final repo = ref.read(learningRepositoryProvider);
      final res = await repo.submitQuiz(widget.quiz.id, _selectedAnswers);
      setState(() => _result = res);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Submission failed: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_result != null) {
      final passed = _result!['passed'] as bool? ?? false;
      final score = _result!['score'] as int? ?? 0;

      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(passed ? Icons.stars : Icons.cancel_outlined, size: 72, color: passed ? AppTheme.successGreen : AppTheme.errorRed),
              const SizedBox(height: 16),
              Text(passed ? 'Quiz Passed!' : 'Quiz Attempt Failed', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Your Score: $score% (Passing Score: ${widget.quiz.passingScorePercentage}%)'),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => setState(() {
                  _result = null;
                  _selectedAnswers.clear();
                }),
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.quiz.title, style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primaryGold)),
            const SizedBox(height: 4),
            Text('Passing Score: ${widget.quiz.passingScorePercentage}% · Max Retries: ${widget.quiz.maxRetries}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
            const Divider(height: 24, color: Colors.white10),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.quiz.questions.length,
              itemBuilder: (context, qIndex) {
                final q = widget.quiz.questions[qIndex];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${qIndex + 1}. ${q.questionText}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 8),
                      ...q.options.map((opt) {
                        final isSelected = _selectedAnswers[q.id] == opt.id;
                        return RadioListTile<String>(
                          value: opt.id,
                          groupValue: _selectedAnswers[q.id],
                          activeColor: AppTheme.primaryGold,
                          title: Text(opt.text),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedAnswers[q.id] = val);
                          },
                        );
                      }),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isSubmitting ? null : _submitQuiz,
              child: _isSubmitting
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                  : const Text('Submit Quiz Answers'),
            ),
          ],
        ),
      ),
    );
  }
}
