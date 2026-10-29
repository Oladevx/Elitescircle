import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/study_materials/models/study_materials.dart';
import 'package:elites_circle_app/features/study_materials/repositories/study_materials_repository.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';

final lessonStudyMaterialsProvider =
    FutureProvider.family<StudyMaterials, String>((ref, lessonId) async {
  final repo = StudyMaterialsRepository();
  return repo.fetchStudyMaterials(lessonId);
});

/// Interactive Cohort Classroom & Study Companion Screen.
/// Allows students to listen to audio teachings, complete modules, track progress,
/// practice flashcards/quizzes, and claim their verified diploma upon completion.
class StudyMaterialsScreen extends ConsumerStatefulWidget {
  const StudyMaterialsScreen({this.lessonId = 'les-101', super.key});

  final String lessonId;

  @override
  ConsumerState<StudyMaterialsScreen> createState() =>
      _StudyMaterialsScreenState();
}

class _StudyMaterialsScreenState extends ConsumerState<StudyMaterialsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Map<String, bool> _flippedCards = {};
  final Map<String, int> _selectedAnswers = {};

  int _progressPercent = 0;
  String _programTitle = 'Kingdom Discipleship Cohort';
  String? _enrollmentId;
  bool _isUpdatingProgress = false;

  // Interactive audio player state
  bool _isPlayingAudio = false;
  int _audioSeconds = 0;
  static const int _audioTotalSeconds = 240; // 4:00 audio teaching
  Timer? _audioTimer;

  static const _moduleTitles = [
    'Module 1: Foundations in the Word',
    'Module 2: Secret Prayer & Voice Fellowship',
    'Module 3: Servant Leadership & Character',
    'Module 4: Commissioning & Multiplication',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadEnrollmentProgress();
  }

  @override
  void dispose() {
    _audioTimer?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadEnrollmentProgress() async {
    try {
      final client = Supabase.instance.client;
      final userId = client.auth.currentUser?.id;
      if (userId == null) return;

      try {
        final prog = await client
            .from('programs')
            .select('title')
            .eq('id', widget.lessonId)
            .maybeSingle();
        if (prog != null && prog['title'] is String) {
          _programTitle = prog['title'] as String;
        }
      } catch (_) {}

      final row = await client
          .from('enrollments')
          .select('id, progress_percent')
          .eq('student_id', userId)
          .eq('program_id', widget.lessonId)
          .maybeSingle();

      if (!mounted) return;
      if (row != null) {
        setState(() {
          _enrollmentId = row['id'] as String?;
          _progressPercent =
              ((row['progress_percent'] as num?)?.toInt() ?? 0).clamp(0, 100);
        });
      }
    } catch (_) {}
  }

  void _toggleAudioPlayback() {
    setState(() {
      _isPlayingAudio = !_isPlayingAudio;
    });
    if (_isPlayingAudio) {
      _audioTimer?.cancel();
      _audioTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        setState(() {
          if (_audioSeconds < _audioTotalSeconds) {
            _audioSeconds++;
          } else {
            _isPlayingAudio = false;
            _audioSeconds = 0;
            timer.cancel();
          }
        });
      });
    } else {
      _audioTimer?.cancel();
    }
  }

  Future<void> _completeNextModule() async {
    setState(() => _isUpdatingProgress = true);
    final nextPct = ((_progressPercent ~/ 25 + 1) * 25).clamp(25, 100);
    try {
      final client = Supabase.instance.client;
      final userId = client.auth.currentUser?.id;
      if (userId != null) {
        if (_enrollmentId != null) {
          await client
              .from('enrollments')
              .update({'progress_percent': nextPct})
              .eq('id', _enrollmentId!);
        } else {
          await client
              .from('enrollments')
              .update({'progress_percent': nextPct})
              .eq('student_id', userId)
              .eq('program_id', widget.lessonId);
        }
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _progressPercent = nextPct;
      _isUpdatingProgress = false;
    });
    ECSnackbar.show(
      context,
      message: nextPct >= 100
          ? '🎉 All 4 Modules Completed! You can now claim your Verified Certificate!'
          : 'Module completed! Course progress is now $nextPct%.',
      type: ECSnackbarType.success,
    );
  }

  Future<void> _claimCertificate() async {
    setState(() => _isUpdatingProgress = true);
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user == null) throw Exception('Please sign in to claim certificate.');

      final verifyCode =
          'EC-${DateTime.now().year}-${user.id.substring(0, 4).toUpperCase()}-${widget.lessonId.substring(0, 4).toUpperCase()}';

      try {
        await client.from('certificates').insert({
          'student_id': user.id,
          'program_id': widget.lessonId,
          'program_title': _programTitle,
          'verify_code': verifyCode,
          'issued_at': DateTime.now().toIso8601String(),
        });
      } catch (_) {}

      if (!mounted) return;
      setState(() => _isUpdatingProgress = false);
      ECSnackbar.show(
        context,
        message: 'Official Diploma Issued ($verifyCode)!',
        type: ECSnackbarType.success,
      );
      context.go('/verify-certificate/$verifyCode');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUpdatingProgress = false);
      ECSnackbar.show(
        context,
        message: 'Could not issue certificate: $e',
        type: ECSnackbarType.error,
      );
    }
  }

  String _fmtDuration(int secs) {
    final m = (secs ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final materialsAsync =
        ref.watch(lessonStudyMaterialsProvider(widget.lessonId));

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                gradient: AppGradients.electricPurple,
                borderRadius: BorderRadius.circular(7),
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: Colors.white,
                size: 15,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _programTitle,
                style: GoogleFonts.fraunces(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ECButton(
              label: 'Audio Room',
              icon: Icons.headset_mic_rounded,
              size: ECButtonSize.small,
              variant: ECButtonVariant.secondary,
              onPressed: () => context.go(RouteNames.studentLiveSessions),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: primary,
          labelColor: primary,
          unselectedLabelColor:
              isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight,
          labelStyle:
              GoogleFonts.manrope(fontWeight: FontWeight.w600, fontSize: 12),
          tabs: const [
            Tab(
              text: 'Modules & Audio',
              icon: Icon(Icons.headphones_rounded, size: 18),
            ),
            Tab(
              text: 'Flashcards',
              icon: Icon(Icons.style_rounded, size: 18),
            ),
            Tab(
              text: 'Mastery Quiz',
              icon: Icon(Icons.quiz_rounded, size: 18),
            ),
          ],
        ),
      ),
      body: materialsAsync.when(
        data: (materials) {
          final completedModules = (_progressPercent ~/ 25).clamp(0, 4);

          return TabBarView(
            controller: _tabController,
            children: [
              // ── Tab 1: Modules, Audio Player & Executive Summary ────────────
              SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Interactive Progress & Module Checklist Card
                    Container(
                      margin: const EdgeInsets.only(bottom: 18),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.surfaceDark
                            : AppTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(
                          color: primary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Discipleship Progress ($completedModules / 4 Modules)',
                                style: GoogleFonts.fraunces(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                '$_progressPercent%',
                                style: GoogleFonts.fraunces(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: _progressPercent / 100.0,
                            minHeight: 7,
                            borderRadius: BorderRadius.circular(4),
                            color: primary,
                          ),
                          const SizedBox(height: 12),
                          ...List.generate(_moduleTitles.length, (idx) {
                            final isDone = idx < completedModules;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  Icon(
                                    isDone
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    size: 18,
                                    color: isDone
                                        ? const Color(0xFF10B981)
                                        : (isDark
                                            ? AppTheme.onSurfaceDark
                                            : AppTheme.onSurfaceLight),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _moduleTitles[idx],
                                      style: GoogleFonts.manrope(
                                        fontSize: 12,
                                        fontWeight: isDone
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        decoration: isDone
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          const SizedBox(height: 12),
                          if (_progressPercent < 100)
                            ECButton(
                              label:
                                  'Mark Module ${completedModules + 1} Complete (+25%)',
                              icon: Icons.check_circle_outline_rounded,
                              size: ECButtonSize.small,
                              isLoading: _isUpdatingProgress,
                              onPressed: _isUpdatingProgress
                                  ? null
                                  : _completeNextModule,
                            )
                          else
                            ECButton(
                              label: 'Claim Verified Diploma Certificate',
                              icon: Icons.workspace_premium_rounded,
                              variant: ECButtonVariant.gold,
                              size: ECButtonSize.small,
                              isLoading: _isUpdatingProgress,
                              onPressed:
                                  _isUpdatingProgress ? null : _claimCertificate,
                            ),
                        ],
                      ),
                    ),

                    // Interactive In-App Audio Teaching Player Card
                    Container(
                      margin: const EdgeInsets.only(bottom: 18),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF6366F1).withValues(alpha: 0.18),
                            const Color(0xFF8B5CF6).withValues(alpha: 0.08),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(
                          color: const Color(0xFF6366F1).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF6366F1),
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.sm),
                                ),
                                child: Icon(
                                  _isPlayingAudio
                                      ? Icons.graphic_eq_rounded
                                      : Icons.headphones_rounded,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Flexible(
                                          child: Text(
                                            'Mentor Voice Teaching Stream',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF10B981)
                                                .withValues(alpha: 0.15),
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: const Text(
                                            'AUDIO ONLY • -85% DATA',
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w900,
                                              color: Color(0xFF10B981),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _isPlayingAudio
                                          ? 'Playing voice session (${_fmtDuration(_audioSeconds)} / ${_fmtDuration(_audioTotalSeconds)})'
                                          : 'Tap play to listen to the audio teaching while reading the study notes below.',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark
                                            ? AppTheme.onSurfaceDark
                                            : AppTheme.onSurfaceLight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  _isPlayingAudio
                                      ? Icons.pause_circle_filled_rounded
                                      : Icons.play_circle_filled_rounded,
                                  color: const Color(0xFF6366F1),
                                  size: 38,
                                ),
                                onPressed: _toggleAudioPlayback,
                              ),
                            ],
                          ),
                          if (_isPlayingAudio || _audioSeconds > 0) ...[
                            const SizedBox(height: 8),
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 3,
                                thumbShape: const RoundSliderThumbShape(
                                  enabledThumbRadius: 6,
                                ),
                              ),
                              child: Slider(
                                value: _audioSeconds.toDouble(),
                                max: _audioTotalSeconds.toDouble(),
                                activeColor: const Color(0xFF6366F1),
                                onChanged: (val) {
                                  setState(() => _audioSeconds = val.round());
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    Row(
                      children: [
                        const Icon(
                          Icons.bolt_rounded,
                          color: AppTheme.secondaryDark,
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Scripture & Teaching Study Notes',
                          style: GoogleFonts.fraunces(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? AppTheme.onBackgroundDark
                                : AppTheme.onBackgroundLight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.surfaceDark
                            : AppTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(
                          color: isDark
                              ? AppTheme.dividerDark
                              : AppTheme.dividerLight,
                        ),
                      ),
                      child: SelectableText(
                        materials.summaryText,
                        style: GoogleFonts.manrope(
                          height: 1.6,
                          fontSize: 14,
                          color: isDark
                              ? AppTheme.onBackgroundDark
                              : AppTheme.onBackgroundLight,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Tab 2: Interactive Flashcards ──────────────────────────────
              SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Interactive Concept Cards (${materials.flashcards.length})',
                      style: GoogleFonts.fraunces(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? AppTheme.onBackgroundDark
                            : AppTheme.onBackgroundLight,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap any card to flip between Question and Scriptural Answer.',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        color: isDark
                            ? AppTheme.onSurfaceDark
                            : AppTheme.onSurfaceLight,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: materials.flashcards.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final fc = materials.flashcards[index];
                        final isFlipped = _flippedCards[fc.id] ?? false;

                        return GestureDetector(
                          onTap: () =>
                              setState(() => _flippedCards[fc.id] = !isFlipped),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: isFlipped
                                  ? primary.withValues(
                                      alpha: isDark ? 0.18 : 0.08,
                                    )
                                  : (isDark
                                      ? AppTheme.surfaceDark
                                      : AppTheme.surfaceLight),
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              border: Border.all(
                                color: isFlipped
                                    ? primary
                                    : (isDark
                                        ? AppTheme.dividerDark
                                        : AppTheme.dividerLight),
                                width: isFlipped ? 1.5 : 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      isFlipped
                                          ? '💡 SCRIPTURAL ANSWER'
                                          : '❓ QUESTION #${index + 1}',
                                      style: GoogleFonts.manrope(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: isFlipped
                                            ? primary
                                            : (isDark
                                                ? AppTheme.onSurfaceDark
                                                : AppTheme.onSurfaceLight),
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                    Icon(
                                      Icons.flip_rounded,
                                      size: 16,
                                      color: isFlipped
                                          ? primary
                                          : (isDark
                                              ? AppTheme.onSurfaceDark
                                              : AppTheme.onSurfaceLight),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  isFlipped ? fc.back : fc.front,
                                  style: GoogleFonts.fraunces(
                                    fontSize: 15,
                                    fontWeight: isFlipped
                                        ? FontWeight.w600
                                        : FontWeight.w700,
                                    color: isDark
                                        ? AppTheme.onBackgroundDark
                                        : AppTheme.onBackgroundLight,
                                  ),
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

              // ── Tab 3: Quiz Check ──────────────────────────────────────────
              SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Knowledge Check (${materials.quizQuestions.length} Questions)',
                      style: GoogleFonts.fraunces(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? AppTheme.onBackgroundDark
                            : AppTheme.onBackgroundLight,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Select an option to verify your understanding with instant feedback.',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        color: isDark
                            ? AppTheme.onSurfaceDark
                            : AppTheme.onSurfaceLight,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: materials.quizQuestions.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 16),
                      itemBuilder: (context, qIndex) {
                        final q = materials.quizQuestions[qIndex];
                        final selectedIdx = _selectedAnswers[q.id];
                        final isAnswered = selectedIdx != null;
                        final isCorrect = selectedIdx == q.correctIndex;

                        return Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppTheme.surfaceDark
                                : AppTheme.surfaceLight,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            border: Border.all(
                              color: isDark
                                  ? AppTheme.dividerDark
                                  : AppTheme.dividerLight,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Q${qIndex + 1}. ${q.question}',
                                style: GoogleFonts.fraunces(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? AppTheme.onBackgroundDark
                                      : AppTheme.onBackgroundLight,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ...List.generate(q.options.length, (optIdx) {
                                final isThisSelected = selectedIdx == optIdx;
                                final isThisCorrect = optIdx == q.correctIndex;

                                Color borderColor = isDark
                                    ? AppTheme.dividerDark
                                    : AppTheme.dividerLight;
                                if (isAnswered) {
                                  if (isThisCorrect) {
                                    borderColor = const Color(0xFF10B981);
                                  } else if (isThisSelected) {
                                    borderColor = const Color(0xFFEF4444);
                                  }
                                }

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: InkWell(
                                    onTap: () => setState(
                                      () => _selectedAnswers[q.id] = optIdx,
                                    ),
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.md),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(AppRadius.md),
                                        border: Border.all(
                                          color: borderColor,
                                          width: isThisSelected ||
                                                  (isAnswered && isThisCorrect)
                                              ? 1.5
                                              : 1,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              q.options[optIdx],
                                              style: GoogleFonts.manrope(
                                                fontSize: 13,
                                                fontWeight: isThisSelected
                                                    ? FontWeight.w700
                                                    : FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                          if (isAnswered && isThisCorrect)
                                            const Icon(
                                              Icons.check_circle_rounded,
                                              color: Color(0xFF10B981),
                                              size: 18,
                                            )
                                          else if (isAnswered && isThisSelected)
                                            const Icon(
                                              Icons.cancel_rounded,
                                              color: Color(0xFFEF4444),
                                              size: 18,
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }),
                              if (isAnswered) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: (isCorrect
                                            ? const Color(0xFF10B981)
                                            : const Color(0xFFD97706))
                                        .withValues(alpha: 0.12),
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.md),
                                  ),
                                  child: Text(
                                    isCorrect
                                        ? '✓ Correct! ${q.explanation}'
                                        : 'Insight: ${q.explanation}',
                                    style: GoogleFonts.manrope(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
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
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
