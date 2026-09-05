import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/study_materials/models/study_materials.dart';
import 'package:elites_circle_app/features/study_materials/repositories/study_materials_repository.dart';

final lessonStudyMaterialsProvider = FutureProvider.family<StudyMaterials, String>((ref, lessonId) async {
  final repo = StudyMaterialsRepository();
  return repo.fetchStudyMaterials(lessonId);
});

/// Premium 2026 Lesson Study Materials Screen — Raycast / Claude Aesthetic.
class StudyMaterialsScreen extends ConsumerStatefulWidget {
  const StudyMaterialsScreen({this.lessonId = 'les-101', super.key});

  final String lessonId;

  @override
  ConsumerState<StudyMaterialsScreen> createState() => _StudyMaterialsScreenState();
}

class _StudyMaterialsScreenState extends ConsumerState<StudyMaterialsScreen>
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final materialsAsync = ref.watch(lessonStudyMaterialsProvider(widget.lessonId));

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(gradient: AppGradients.electricPurple, borderRadius: BorderRadius.circular(7)),
              child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 15),
            ),
            const SizedBox(width: 10),
            Text('Lesson Study Materials', style: GoogleFonts.fraunces(fontWeight: FontWeight.w700, fontSize: 16)),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: primary,
          labelColor: primary,
          unselectedLabelColor: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight,
          labelStyle: GoogleFonts.manrope(fontWeight: FontWeight.w600, fontSize: 12),
          tabs: const [
            Tab(text: 'Summary', icon: Icon(Icons.summarize_rounded, size: 18)),
            Tab(text: 'Flashcards', icon: Icon(Icons.style_rounded, size: 18)),
            Tab(text: 'Quiz Check', icon: Icon(Icons.quiz_rounded, size: 18)),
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
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Low-Bandwidth Audio Mode Card
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF6366F1).withValues(alpha: 0.15),
                            const Color(0xFF8B5CF6).withValues(alpha: 0.08),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.25)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF6366F1),
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            child: const Icon(Icons.headphones_rounded, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Text(
                                      'Low-Bandwidth Audio Mode',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      '-85% DATA',
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF10B981),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Stream crystal-clear discipleship audio while commuting or multitasking.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.play_circle_filled_rounded, color: Color(0xFF6366F1), size: 32),
                            tooltip: 'Play Audio Stream',
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('🎧 Playing audio stream in low-bandwidth background mode.'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Icon(Icons.bolt_rounded, color: AppTheme.secondaryDark, size: 22),
                        const SizedBox(width: 8),
                        Text('Pre-Generated Key Takeaways',
                          style: GoogleFonts.fraunces(fontSize: 18, fontWeight: FontWeight.w800,
                            color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF34D399).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.cached_rounded, size: 12, color: Color(0xFF34D399)),
                          const SizedBox(width: 4),
                          Text('Cached at Publish Time (Zero Latency)',
                            style: GoogleFonts.manrope(fontSize: 10, color: const Color(0xFF34D399), fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
                      ),
                      child: SelectableText(
                        materials.summaryText,
                        style: GoogleFonts.manrope(height: 1.6, fontSize: 14,
                          color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
                      ),
                    ),
                  ],
                ),
              ),

              // Tab 2: Interactive Flashcards
              SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Interactive Concept Cards (${materials.flashcards.length})',
                      style: GoogleFonts.fraunces(fontSize: 18, fontWeight: FontWeight.w800,
                        color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                    const SizedBox(height: 4),
                    Text('Tap any card to flip between Question and Answer.',
                      style: GoogleFonts.manrope(fontSize: 12, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                    const SizedBox(height: 16),

                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: materials.flashcards.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final fc = materials.flashcards[index];
                        final isFlipped = _flippedCards[fc.id] ?? false;

                        return GestureDetector(
                          onTap: () => setState(() => _flippedCards[fc.id] = !isFlipped),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: isFlipped
                                  ? primary.withValues(alpha: isDark ? 0.18 : 0.08)
                                  : (isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight),
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              border: Border.all(color: isFlipped ? primary : (isDark ? AppTheme.dividerDark : AppTheme.dividerLight), width: isFlipped ? 1.5 : 1),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      isFlipped ? '💡 ANSWER' : '❓ QUESTION #${index + 1}',
                                      style: GoogleFonts.manrope(fontSize: 10, fontWeight: FontWeight.w700,
                                        color: isFlipped ? primary : (isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight), letterSpacing: 0.8),
                                    ),
                                    Icon(Icons.flip_rounded, size: 16, color: isFlipped ? primary : (isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  isFlipped ? fc.back : fc.front,
                                  style: GoogleFonts.fraunces(fontSize: 15, fontWeight: isFlipped ? FontWeight.w500 : FontWeight.w700,
                                    color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight),
                                ),
                              ],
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
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Knowledge Verification Quiz',
                      style: GoogleFonts.fraunces(fontSize: 18, fontWeight: FontWeight.w800,
                        color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                    const SizedBox(height: 4),
                    Text('Test your mastery of lesson concepts with instant feedback.',
                      style: GoogleFonts.manrope(fontSize: 12, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                    const SizedBox(height: 16),

                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: materials.quizQuestions.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final qq = materials.quizQuestions[index];
                        final selectedIndex = _selectedAnswers[qq.id];

                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Q${index + 1}: ${qq.question}',
                                style: GoogleFonts.fraunces(fontWeight: FontWeight.w700, fontSize: 14,
                                  color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                              const SizedBox(height: 12),

                              ...List.generate(qq.options.length, (optIdx) {
                                final optionText = qq.options[optIdx];
                                final isSelected = selectedIndex == optIdx;
                                final isCorrect = optIdx == qq.correctIndex;

                                Color bg = isDark ? const Color(0xFF16112A) : const Color(0xFFF8FAFC);
                                Color borderColor = isDark ? AppTheme.dividerDark : AppTheme.dividerLight;

                                if (selectedIndex != null) {
                                  if (isSelected && isCorrect) { bg = const Color(0xFF34D399).withValues(alpha: 0.18); borderColor = const Color(0xFF34D399); }
                                  if (isSelected && !isCorrect) { bg = const Color(0xFFEF4444).withValues(alpha: 0.18); borderColor = const Color(0xFFEF4444); }
                                  if (!isSelected && isCorrect) { bg = const Color(0xFF34D399).withValues(alpha: 0.1); borderColor = const Color(0xFF34D399); }
                                }

                                return GestureDetector(
                                  onTap: () => setState(() => _selectedAnswers[qq.id] = optIdx),
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: bg,
                                      borderRadius: BorderRadius.circular(AppRadius.md),
                                      border: Border.all(color: borderColor),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(child: Text(optionText, style: GoogleFonts.manrope(fontSize: 13,
                                          color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight))),
                                        if (selectedIndex != null && isCorrect)
                                          const Icon(Icons.check_circle_rounded, color: Color(0xFF34D399), size: 18),
                                        if (selectedIndex != null && isSelected && !isCorrect)
                                          const Icon(Icons.cancel_rounded, color: Color(0xFFEF4444), size: 18),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ],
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
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
