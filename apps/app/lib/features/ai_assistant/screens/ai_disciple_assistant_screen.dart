import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/features/ai_assistant/models/ai_response.dart';
import 'package:kingdom_mentor_app/features/ai_assistant/repositories/ai_assistant_repository.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_snackbar.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_text_field.dart';

class AiDiscipleAssistantScreen extends StatefulWidget {
  const AiDiscipleAssistantScreen({super.key});

  @override
  State<AiDiscipleAssistantScreen> createState() => _AiDiscipleAssistantScreenState();
}

class _AiDiscipleAssistantScreenState extends State<AiDiscipleAssistantScreen> {
  final _questionController = TextEditingController();
  bool _isLoading = false;
  AiResponse? _lastResponse;
  String _selectedMentorId = 'mentor-1';
  String _selectedMentorName = 'Dr. Sarah Vance';

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  Future<void> _askQuestion() async {
    final q = _questionController.text.trim();
    if (q.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final repo = AiAssistantRepository();
      final response = await repo.askAssistant(
        mentorId: _selectedMentorId,
        question: q,
      );

      if (mounted) {
        setState(() => _lastResponse = response);
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context, message: 'AI query failed: $e', type: ECSnackbarType.error);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _runIsolationTest() async {
    final repo = AiAssistantRepository();
    final result = await repo.runIsolationTest();

    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.shield_rounded, color: Colors.green),
              SizedBox(width: 8),
              Text('Cross-Mentor Vector Isolation'),
            ],
          ),
          content: Text(result['testResult'] as String),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Disciple Assistant (RAG)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.security_rounded),
            tooltip: 'Verify Vector Isolation',
            onPressed: _runIsolationTest,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.psychology_rounded, size: 28, color: Colors.purple),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Mentor Curriculum Assistant',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text('Answers strictly grounded in your mentor\'s uploaded teachings with mandatory source citations.'),
            const SizedBox(height: AppSpacing.md),

            // Hard Vector Scoping Boundary Banner
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: Colors.purple.shade200),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_rounded, size: 18, color: Colors.purple),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      '🔒 HARD QUERY BOUNDARY: Scoped exclusively to $_selectedMentorName\'s Vectors',
                      style: const TextStyle(color: Colors.purple, fontWeight: FontWeight.bold, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            ECTextField(
              controller: _questionController,
              label: 'Ask a question about your mentor\'s lessons',
              hint: 'e.g., What are the core principles of Kingdom leadership & stewardship?',
            ),
            const SizedBox(height: AppSpacing.md),

            ECButton(
              label: 'Ask AI Disciple Assistant',
              isLoading: _isLoading,
              onPressed: _askQuestion,
            ),
            const SizedBox(height: AppSpacing.xl),

            if (_lastResponse != null) ...[
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  side: BorderSide(
                    color: _lastResponse!.grounded
                        ? Colors.purple.shade300
                        : Colors.orange.shade300,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _lastResponse!.grounded ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
                            color: _lastResponse!.grounded ? Colors.purple : Colors.orange,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            _lastResponse!.grounded ? 'Grounded Curriculum Answer' : 'Outside Uploaded Curriculum',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SelectableText(_lastResponse!.answer),
                      const SizedBox(height: AppSpacing.lg),

                      if (_lastResponse!.citations.isNotEmpty) ...[
                        const Text('Mandatory Source Citations:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        const SizedBox(height: 6),
                        ..._lastResponse!.citations.map((c) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.purple.shade50,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.bookmark_rounded, size: 14, color: Colors.purple),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '[Source: ${c.lessonTitle}]',
                                    style: const TextStyle(fontSize: 11, color: Colors.purple, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
