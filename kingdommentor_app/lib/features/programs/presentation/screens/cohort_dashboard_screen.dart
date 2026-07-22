import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/auth/providers/profile_provider.dart';
import 'package:kingdommentor_app/features/programs/models/mentorship_program.dart';
import 'package:kingdommentor_app/features/programs/providers/program_provider.dart';
import 'package:go_router/go_router.dart';

class CohortDashboardScreen extends ConsumerStatefulWidget {
  final String programId;

  const CohortDashboardScreen({super.key, required this.programId});

  @override
  ConsumerState<CohortDashboardScreen> createState() => _CohortDashboardScreenState();
}

class _CohortDashboardScreenState extends ConsumerState<CohortDashboardScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _postAnnouncement(String mentorId) async {
    if (_titleController.text.trim().isEmpty || _contentController.text.trim().isEmpty) return;

    try {
      final repo = ref.read(programRepositoryProvider);
      await repo.postAnnouncement(widget.programId, mentorId, _titleController.text.trim(), _contentController.text.trim());
      
      _titleController.clear();
      _contentController.clear();
      ref.refresh(cohortAnnouncementsProvider(widget.programId));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Announcement posted!'), backgroundColor: AppTheme.successGreen),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    }
  }

  Future<void> _toggleStatus(MentorshipProgram program, ProgramStatus newStatus) async {
    try {
      final repo = ref.read(programRepositoryProvider);
      await repo.changeProgramStatus(program.id, newStatus);
      ref.refresh(publishedProgramsProvider(null));
      ref.refresh(mentorProgramsProvider);
      setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(programRepositoryProvider);
    final currentUser = ref.watch(currentUserProvider);
    final rosterAsync = ref.watch(cohortRosterProvider(widget.programId));
    final announcementsAsync = ref.watch(cohortAnnouncementsProvider(widget.programId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cohort Dashboard'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/profile'),
        ),
      ),
      body: FutureBuilder<MentorshipProgram?>(
        future: repo.fetchProgramById(widget.programId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final program = snapshot.data;
          if (program == null) {
            return const Center(child: Text('Program not found'));
          }

          final isMentorOwner = currentUser?.id == program.mentorId;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Program Banner Header Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  program.title,
                                  style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textLight),
                                ),
                                const SizedBox(height: 4),
                                Text('Status: ${program.status.displayName}', style: const TextStyle(color: AppTheme.primaryGold)),
                              ],
                            ),
                            if (isMentorOwner) ...[
                              Row(
                                children: [
                                  if (program.status == ProgramStatus.draft)
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successGreen),
                                      onPressed: () => _toggleStatus(program, ProgramStatus.published),
                                      icon: const Icon(Icons.publish),
                                      label: const Text('Publish Cohort'),
                                    ),
                                  if (program.status == ProgramStatus.published)
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(foregroundColor: AppTheme.warningAmber),
                                      onPressed: () => _toggleStatus(program, ProgramStatus.closed),
                                      icon: const Icon(Icons.lock),
                                      label: const Text('Close Enrollment'),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Mentor Broadcast Form
                    if (isMentorOwner) ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Broadcast Cohort Announcement', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _titleController,
                                decoration: const InputDecoration(hintText: 'Announcement Title'),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _contentController,
                                maxLines: 3,
                                decoration: const InputDecoration(hintText: 'Write broadcast message to all enrolled disciples...'),
                              ),
                              const SizedBox(height: 16),
                              Align(
                                alignment: Alignment.centerRight,
                                child: ElevatedButton.icon(
                                  onPressed: () => _postAnnouncement(currentUser!.id),
                                  icon: const Icon(Icons.send),
                                  label: const Text('Broadcast Message'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Announcements Feed
                    Text('Cohort Announcements', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    announcementsAsync.when(
                      data: (announcements) {
                        if (announcements.isEmpty) {
                          return const Card(child: Padding(padding: EdgeInsets.all(20), child: Text('No announcements yet.')));
                        }
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: announcements.length,
                          itemBuilder: (context, index) {
                            final ann = announcements[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: const Icon(Icons.campaign, color: AppTheme.primaryGold),
                                title: Text(ann.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text(ann.content),
                                trailing: Text(ann.createdAt.toIso8601String().split('T')[0], style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                              ),
                            );
                          },
                        );
                      },
                      loading: () => const CircularProgressIndicator(),
                      error: (err, _) => Text('Error loading announcements: $err'),
                    ),
                    const SizedBox(height: 24),

                    // Cohort Student Roster
                    Text('Enrolled Disciples (${program.enrolledCount})', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    rosterAsync.when(
                      data: (roster) {
                        if (roster.isEmpty) {
                          return const Card(child: Padding(padding: EdgeInsets.all(20), child: Text('No students currently enrolled.')));
                        }
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: roster.length,
                          itemBuilder: (context, index) {
                            final item = roster[index];
                            return Card(
                              child: ListTile(
                                leading: const CircleAvatar(backgroundColor: AppTheme.primaryGold, child: Icon(Icons.person, color: Colors.black)),
                                title: Text(item.studentName ?? 'Disciple Student'),
                                subtitle: Text('Enrolled: ${item.enrolledAt.toIso8601String().split("T")[0]}'),
                                trailing: isMentorOwner
                                    ? IconButton(
                                        icon: const Icon(Icons.person_remove, color: AppTheme.errorRed),
                                        onPressed: () async {
                                          await repo.removeStudentFromCohort(widget.programId, item.studentId);
                                          ref.refresh(cohortRosterProvider(widget.programId));
                                        },
                                      )
                                    : null,
                              ),
                            );
                          },
                        );
                      },
                      loading: () => const CircularProgressIndicator(),
                      error: (err, _) => Text('Error loading roster: $err'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
