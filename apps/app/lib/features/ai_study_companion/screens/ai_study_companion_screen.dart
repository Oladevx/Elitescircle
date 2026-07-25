import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/features/ai_study_companion/models/study_materials.dart';
import 'package:kingdom_mentor_app/features/ai_study_companion/repositories/ai_study_repository.dart';

final studyMaterialsProvider =
    FutureProvider.family<StudyMaterials, String>((ref, lessonId) async {
  final repo = AiStudyRepository();
  return repo.fetchStudyMaterials(lessonId);
});

class AiStudyCompanionScreen extends ConsumerStatefulWidget {
  const AiStudyCompanionScreen({this.lessonId = 'les-101', super.key});

  final String lessonId;

  @override
  ConsumerState<AiStudyCompanionScreen> createState() => _AiStudyCompanionScreenState();
}

class _AiStudyCompanionScreenState extends ConsumerState<AiStudyCompanionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Map<String, bool> _flippedCards = {};
  final Map<String, int> _selectedAnswers = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final materialsAsync = ref.watch(studyMaterialsProvider(widget.lessonId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Study Companion'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Summary', icon: Icon(Icons.summarize_rounded)),
            Tab(text: 'Flashcards', icon: Icon(Icons.style_rounded)),
            Tab(text: 'Quiz Check', icon: Icon(Icons.quiz_rounded)),
          ],
        ),
      ),
      body: materialsAsync.when(
        data: (materials) {
          return TabBarView(
            controller: _tabController,
            children: [
              // Tab 1: Executive Summary
              SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.bolt_rounded, color: Colors.amber, size: 28),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Pre-Generated Lesson Takeaways',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.cached_rounded, size: 14, color: Colors.green),
                          SizedBox(width: 4),
                          Text(
                            'Cached at Publish Time (Zero Latency)',
                            style: TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: SelectableText(
                          materials.summaryText,
                          style: const TextStyle(height: 1.6, fontSize: 15),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Tab 2: Interactive Flashcards
              SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Interactive Concept Flashcards (${materials.flashcards.length} Cards)',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    const Text('Tap any card to flip between Question and Answer.'),
                    const SizedBox(height: AppSpacing.lg),

                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: materials.flashcards.length,
                      separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final fc = materials.flashcards[index];
                        final isFlipped = _flippedCards[fc.id] ?? false;

                        return InkWell(
                          onTap: () => setState(() => _flippedCards[fc.id] = !isFlipped),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: Card(
                            elevation: 0,
                            color: isFlipped
                                ? Colors.purple.shade50
                                : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              side: BorderSide(
                                color: isFlipped ? Colors.purple : Theme.of(context).colorScheme.outlineVariant,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.xl),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        isFlipped ? '💡 ANSWER' : '❓ QUESTION (CARD #${index + 1})',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: isFlipped ? Colors.purple : Colors.grey,
                                        ),
                                      ),
                                      const Icon(Icons.flip_rounded, size: 18, color: Colors.grey),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  Text(
                                    isFlipped ? fc.back : fc.front,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: isFlipped ? FontWeight.normal : FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Tab 3: Interactive Knowledge Check Quiz
              SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Knowledge Verification Quiz',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    const Text('Test your mastery of lesson concepts with instant feedback.'),
                    const SizedBox(height: AppSpacing.lg),

                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: materials.quizQuestions.length,
                      separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.lg),
                      itemBuilder: (context, index) {
                        final qq = materials.quizQuestions[index];
                        final selectedIndex = _selectedAnswers[qq.id];

                        return Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            side: BorderSide(
                              color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Question ${index + 1}: ${qq.question}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                                const SizedBox(height: AppSpacing.md),

                                ...List.generate(qq.options.length, (optIdx) {
                                  final optionText = qq.options[optIdx];
                                  final isSelected = selectedIndex == optIdx;
                                  final isCorrect = optIdx == qq.correctIndex;

                                  Color optColor = Theme.of(context).colorScheme.surface;
                                  if (selectedIndex != null) {
                                    if (isSelected && isCorrect) optColor = Colors.green.shade100;
                                    if (isSelected && !isCorrect) optColor = Colors.red.shade100;
                                    if (!isSelected && isCorrect) optColor = Colors.green.shade50;
                                  }

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                                    child: RadioListTile<int>(
                                      value: optIdx,
                                      groupValue: selectedIndex,
                                      tileColor: optColor,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
                                      title: Text(optionText),
                                      onChanged: (val) {
                                        if (val != null) {
                                          setState(() => _selectedAnswers[qq.id] = val);
                                        }
                                      },
                                    ),
                                  );
                                }),

                                if (selectedIndex != null) ...[
                                  const SizedBox(height: AppSpacing.md),
                                  Container(
                                    padding: const EdgeInsets.all(AppSpacing.md),
                                    decoration: BoxDecoration(
                                      color: selectedIndex == qq.correctIndex
                                          ? Colors.green.shade50
                                          : Colors.red.shade50,
                                      borderRadius: BorderRadius.circular(AppRadius.sm),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          selectedIndex == qq.correctIndex
                                              ? Icons.check_circle_rounded
                                              : Icons.cancel_rounded,
                                          color: selectedIndex == qq.correctIndex ? Colors.green : Colors.red,
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                        Expanded(
                                          child: Text(
                                            qq.explanation,
                                            style: const TextStyle(fontSize: 12),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Text('Error loading study materials: $err'),
      ),
    );
  }
}
