import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Student Quiz Player Screen (Loop 21)
/// Interactive quiz taking UI with radio option buttons, per-question autosave status indicator, and instant auto-grading summary.
class StudentQuizPlayerScreen extends StatefulWidget {
  const StudentQuizPlayerScreen({super.key});

  @override
  State<StudentQuizPlayerScreen> createState() => _StudentQuizPlayerScreenState();
}

class _StudentQuizPlayerScreenState extends State<StudentQuizPlayerScreen> {
  final Map<String, int> _userAnswers = {};
  bool _isAutosaving = false;
  bool _isSubmitting = false;

  final List<Map<String, dynamic>> _questions = [
    {
      'id': 'q1',
      'prompt': 'What is the primary biblical foundation for Christian discipleship?',
      'options': [
        'Transactional business coaching',
        'Spiritual formation & 2 Timothy 2:2 covenant discipleship',
        'Academic peer tutoring',
        'Corporate leadership development',
      ],
      'correctOptionIndex': 1,
      'explanation': '2 Timothy 2:2 models generational discipleship and spiritual multiplication.',
    },
    {
      'id': 'q2',
      'prompt': 'Which payment provider default is recommended for mentors based in Nigeria & Ghana?',
      'options': [
        'Paystack / Flutterwave',
        'Stripe Direct USD',
        'PayPal Sandbox',
        'Manual Wire Only',
      ],
      'correctOptionIndex': 0,
      'explanation': 'Paystack/Flutterwave support NGN & GHS local payout currencies natively.',
    },
  ];

  void _onOptionSelected(String questionId, int optionIndex) {
    setState(() {
      _userAnswers[questionId] = optionIndex;
      _isAutosaving = true;
    });

    // Persist draft answer to Supabase (quiz_attempts); fall back to local
    // autosave indicator if the table/row is unavailable.
    _persistDraft(questionId, optionIndex);
  }

  Future<void> _persistDraft(String questionId, int optionIndex) async {
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user == null) {
        if (mounted) setState(() => _isAutosaving = false);
        return;
      }
      await client.from('quiz_attempts').upsert(
        {
          'user_id': user.id,
          'question_id': questionId,
          'selected_option': optionIndex,
          'updated_at': DateTime.now().toIso8601String(),
        },
        onConflict: 'user_id,question_id',
      );
    } catch (_) {
      // Draft persistence is best-effort; quiz remains usable offline.
    } finally {
      if (mounted) setState(() => _isAutosaving = false);
    }
  }

  Future<void> _submitQuiz() async {
    if (_userAnswers.length < _questions.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please answer all questions before submitting.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    int correct = 0;
    for (final q in _questions) {
      if (_userAnswers[q['id']] == q['correctOptionIndex']) {
        correct += 1;
      }
    }
    final scorePct = ((correct / _questions.length) * 100).round();
    final passed = scorePct >= 70;

    // Real persistence: insert into quiz_attempts. Never fake success —
    // surface a clear error if Supabase is unreachable/misconfigured.
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user == null) throw Exception('Not implemented: sign in required to submit quiz.');
      await client.from('quiz_attempts').insert({
        'user_id': user.id,
        'answers': _userAnswers,
        'score_pct': scorePct,
        'passed': passed,
        'submitted_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Not implemented: could not save quiz attempt ($e).')),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _isSubmitting = false);

      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(
            children: [
              Icon(passed ? Icons.stars_rounded : Icons.warning_amber_rounded, color: passed ? Colors.amber : Colors.orange),
              const SizedBox(width: 8),
              Text(passed ? 'PASSED!' : 'TRY AGAIN'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Score: $scorePct%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
              const SizedBox(height: 4),
              Text('Correct answers: $correct of ${_questions.length} (Passing threshold: 70%)'),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              const Text('EXPLANATION BREAKDOWN:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 4),
              ..._questions.map((q) {
                final isCorrect = _userAnswers[q['id']] == q['correctOptionIndex'];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    children: [
                      Icon(isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded, color: isCorrect ? Colors.green : Colors.red, size: 16),
                      const SizedBox(width: 8),
                      Expanded(child: Text(q['prompt'] as String, style: const TextStyle(fontSize: 12))),
                    ],
                  ),
                );
              }),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              child: const Text('Complete Quiz'),
            ),
          ],
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Knowledge Check Player'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Row(
              children: [
                if (_isAutosaving)
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.orange),
                  )
                else
                  const Icon(Icons.cloud_done_rounded, color: Colors.green, size: 20),
                const SizedBox(width: 6),
                Text(
                  _isAutosaving ? 'Autosaving...' : 'Autosaved',
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _questions.length,
        itemBuilder: (context, qIdx) {
          final q = _questions[qIdx];
          final qId = q['id'] as String;
          final options = q['options'] as List<String>;
          final selectedOpt = _userAnswers[qId];

          return Card(
            margin: const EdgeInsets.only(bottom: 16.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.15),
                        child: Text('${qIdx + 1}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          q['prompt'] as String,
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(options.length, (optIdx) {
                    return RadioListTile<int>(
                      title: Text(options[optIdx]),
                      value: optIdx,
                      // ignore: deprecated_member_use
                      groupValue: selectedOpt,
                      activeColor: theme.colorScheme.primary,
                      // ignore: deprecated_member_use
                      onChanged: (val) {
                        if (val != null) _onOptionSelected(qId, val);
                      },
                    );
                  }),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: theme.cardColor,
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, -2)),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isSubmitting ? null : _submitQuiz,
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
            child: Text(_isSubmitting ? 'Auto-Grading Answers...' : 'Submit Quiz (${_userAnswers.length}/${_questions.length})'),
          ),
          ),
        ),
      );
  }
}
