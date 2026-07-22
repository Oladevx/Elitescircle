import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/learning/models/curriculum_lesson.dart';
import 'package:kingdommentor_app/features/learning/models/curriculum_module.dart';
import 'package:kingdommentor_app/features/learning/providers/learning_provider.dart';
import 'package:kingdommentor_app/features/learning/presentation/widgets/quiz_player_widget.dart';

class CurriculumPlayerScreen extends ConsumerStatefulWidget {
  final String programId;

  const CurriculumPlayerScreen({super.key, required this.programId});

  @override
  ConsumerState<CurriculumPlayerScreen> createState() => _CurriculumPlayerScreenState();
}

class _CurriculumPlayerScreenState extends ConsumerState<CurriculumPlayerScreen> {
  CurriculumLesson? _activeLesson;

  @override
  Widget build(BuildContext context) {
    final curriculumAsync = ref.watch(programCurriculumProvider(widget.programId));
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: Text(_activeLesson != null ? _activeLesson!.title : 'Program Curriculum'),
      ),
      body: curriculumAsync.when(
        data: (modules) {
          if (modules.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.school_outlined, size: 64, color: AppTheme.textMuted),
                    const SizedBox(height: 16),
                    Text('No modules published yet for this program.', style: GoogleFonts.outfit(fontSize: 20, color: AppTheme.textMuted)),
                  ],
                ),
              ),
            );
          }

          _activeLesson ??= modules.first.lessons.isNotEmpty ? modules.first.lessons.first : null;

          return Row(
            children: [
              // Sidebar: Modules & Lessons Accordion
              SizedBox(
                width: isDesktop ? 320 : 260,
                child: Drawer(
                  backgroundColor: AppTheme.cardNavy,
                  child: ListView.builder(
                    itemCount: modules.length,
                    itemBuilder: (context, mIndex) {
                      final module = modules[mIndex];
                      return ExpansionTile(
                        initiallyExpanded: true,
                        iconColor: AppTheme.primaryGold,
                        collapsedIconColor: AppTheme.textMuted,
                        title: Text(module.title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15)),
                        children: module.lessons.map((lesson) {
                          final isSelected = _activeLesson?.id == lesson.id;
                          return ListTile(
                            selected: isSelected,
                            selectedTileColor: AppTheme.surfaceNavy,
                            leading: Icon(
                              _getLessonIcon(lesson.contentType),
                              size: 18,
                              color: isSelected ? AppTheme.primaryGold : AppTheme.textMuted,
                            ),
                            title: Text(lesson.title, style: TextStyle(fontSize: 13, color: isSelected ? AppTheme.primaryGold : AppTheme.textLight)),
                            onTap: () => setState(() => _activeLesson = lesson),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
              ),

              // Main Viewer Area
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: _activeLesson == null
                      ? const Center(child: Text('Select a lesson to begin learning'))
                      : _buildLessonViewer(_activeLesson!),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading curriculum: $err')),
      ),
    );
  }

  IconData _getLessonIcon(ContentType type) {
    switch (type) {
      case ContentType.video:
        return Icons.play_circle_fill;
      case ContentType.audio:
        return Icons.headset;
      case ContentType.pdf:
        return Icons.picture_as_pdf;
      case ContentType.slides:
        return Icons.slideshow;
      case ContentType.quiz:
        return Icons.quiz;
      case ContentType.assignment:
        return Icons.assignment;
    }
  }

  Widget _buildLessonViewer(CurriculumLesson lesson) {
    if (lesson.contentType == ContentType.quiz) {
      final quizAsync = ref.watch(lessonQuizProvider(lesson.id));
      return quizAsync.when(
        data: (quiz) => quiz != null ? QuizPlayerWidget(quiz: quiz) : const Text('Quiz not configured'),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Text('Error loading quiz: $err'),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Chip(
                backgroundColor: AppTheme.surfaceNavy,
                label: Text(lesson.contentType.displayName, style: const TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 16),
              Text(lesson.title, style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold)),
              const Divider(height: 32, color: Colors.white10),
              if (lesson.bodyText != null) ...[
                Text(lesson.bodyText!, style: GoogleFonts.inter(height: 1.6, fontSize: 16)),
                const SizedBox(height: 24),
              ],
              if (lesson.r2StorageKey != null) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: AppTheme.surfaceNavy, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      const Icon(Icons.cloud_download, color: AppTheme.primaryGold, size: 32),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Streaming Media Asset (Cloudflare R2)', style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('R2 Storage Key: ${lesson.r2StorageKey}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          final repo = ref.read(learningRepositoryProvider);
                          final url = await repo.fetchPlaybackUrl('mock_user', lesson.id);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Presigned URL: $url')));
                          }
                        },
                        child: const Text('Play Stream'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successGreen),
                icon: const Icon(Icons.check_circle),
                label: const Text('Mark Lesson as Complete'),
                onPressed: () async {
                  final repo = ref.read(learningRepositoryProvider);
                  await repo.updateLessonProgress(lessonId: lesson.id, positionSeconds: 0, watchSeconds: 0, forceComplete: true);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lesson marked complete!'), backgroundColor: AppTheme.successGreen));
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
