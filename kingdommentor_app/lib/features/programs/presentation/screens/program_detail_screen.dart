import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/programs/models/mentorship_program.dart';
import 'package:kingdommentor_app/features/programs/providers/program_provider.dart';
import 'package:go_router/go_router.dart';

class ProgramDetailScreen extends ConsumerStatefulWidget {
  final String programId;

  const ProgramDetailScreen({super.key, required this.programId});

  @override
  ConsumerState<ProgramDetailScreen> createState() => _ProgramDetailScreenState();
}

class _ProgramDetailScreenState extends ConsumerState<ProgramDetailScreen> {
  bool _isEnrolling = false;

  Future<void> _handleEnrollment(MentorshipProgram program) async {
    setState(() => _isEnrolling = true);

    try {
      final repo = ref.read(programRepositoryProvider);
      final result = await repo.enrollInProgram(program.id);

      if (result['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).clearSnackBars();
          ref.refresh(publishedProgramsProvider(null));
          ref.refresh(studentEnrolledProgramsProvider);
          context.go('/cohort/${program.id}');
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['error'] ?? 'Enrollment failed'),
              backgroundColor: AppTheme.errorRed,
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.only(bottom: 70, left: 16, right: 16),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.errorRed,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.only(bottom: 70, left: 16, right: 16),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isEnrolling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(programRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Program Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/discovery'),
        ),
      ),
      body: FutureBuilder<MentorshipProgram?>(
        future: repo.fetchProgramById(widget.programId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primaryGold));
          }
          final program = snapshot.data;
          if (program == null) {
            return const Center(child: Text('Program not found'));
          }

          final isDesktop = MediaQuery.of(context).size.width > 900;

          return Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isDesktop ? 24 : 14),
              child: Container(
                constraints: BoxConstraints(maxWidth: isDesktop ? 900 : 500),
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(isDesktop ? 36 : 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Chip(
                              backgroundColor: AppTheme.surfaceNavy,
                              label: Text(
                                program.programType.displayName,
                                style: const TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold),
                              ),
                            ),
                            Text(
                              program.price == 0 ? 'FREE' : '\$${program.price.toStringAsFixed(2)}',
                              style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryGold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          program.title,
                          style: GoogleFonts.outfit(fontSize: isDesktop ? 28 : 22, fontWeight: FontWeight.bold, color: AppTheme.textLight, height: 1.2),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Led by ${program.mentorName ?? "Kingdom Mentor"} · ${program.durationWeeks} Weeks Duration',
                          style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 13),
                        ),
                        const Divider(height: 32, color: Colors.white10),
                        Text(
                          'About this Mentorship',
                          style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          program.description,
                          style: GoogleFonts.inter(color: AppTheme.textMuted, height: 1.6, fontSize: 14),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceNavy,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Column(
                                children: [
                                  const Icon(Icons.people_outline, color: AppTheme.primaryGold),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${program.enrolledCount}${program.isUnlimited ? "" : "/${program.maxStudents}"}',
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  const Text('Capacity', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                                ],
                              ),
                              Column(
                                children: [
                                  const Icon(Icons.access_time, color: AppTheme.primaryGold),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${program.durationWeeks} Wks',
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  const Text('Duration', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: (program.isFull || _isEnrolling) ? null : () => _handleEnrollment(program),
                            child: _isEnrolling
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                                  )
                                : Text(program.isFull ? 'Cohort Full' : 'Enroll Now in Program'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
