import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/certificates/providers/certificate_provider.dart';
import 'package:kingdommentor_app/features/programs/providers/program_provider.dart';
import 'package:go_router/go_router.dart';

class StudentDashboardScreen extends ConsumerWidget {
  const StudentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enrolledAsync = ref.watch(studentEnrolledProgramsProvider);
    final certificatesAsync = ref.watch(userCertificatesProvider);
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Discipleship Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.explore),
            onPressed: () => context.go('/discovery'),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => context.go('/profile'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Discipleship Overview',
                  style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.textLight),
                ),
                const SizedBox(height: 8),
                Text(
                  'Track your enrolled cohorts, access learning curriculum, and download earned certificates.',
                  style: GoogleFonts.inter(color: AppTheme.textMuted),
                ),
                const SizedBox(height: 24),

                // Metrics Row
                Row(
                  children: [
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.class_, color: AppTheme.primaryGold, size: 28),
                              const SizedBox(height: 8),
                              enrolledAsync.when(
                                data: (p) => Text('${p.length}', style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.bold)),
                                loading: () => const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                                error: (_, __) => const Text('0'),
                              ),
                              const Text('Enrolled Programs', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.workspace_premium, color: AppTheme.successGreen, size: 28),
                              const SizedBox(height: 8),
                              certificatesAsync.when(
                                data: (c) => Text('${c.length}', style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.bold)),
                                loading: () => const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                                error: (_, __) => const Text('0'),
                              ),
                              const Text('Earned Certificates', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Active Enrolled Programs Section
                Text('Active Cohorts', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                enrolledAsync.when(
                  data: (programs) {
                    if (programs.isEmpty) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('You are not currently enrolled in any mentorship program.'),
                              ElevatedButton(
                                onPressed: () => context.go('/discovery'),
                                child: const Text('Browse Catalog'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: programs.length,
                      itemBuilder: (context, index) {
                        final prog = programs[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: const CircleAvatar(backgroundColor: AppTheme.primaryGold, child: Icon(Icons.school, color: Colors.black)),
                            title: Text(prog.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('Led by ${prog.mentorName ?? "Kingdom Mentor"} · ${prog.durationWeeks} Weeks'),
                            trailing: Wrap(
                              spacing: 8,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () => context.go('/community/${prog.id}'),
                                  icon: const Icon(Icons.forum, size: 16),
                                  label: const Text('Community'),
                                ),
                                ElevatedButton.icon(
                                  onPressed: () => context.go('/curriculum/${prog.id}'),
                                  icon: const Icon(Icons.play_circle, size: 16),
                                  label: const Text('Curriculum'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Text('Error loading enrolled programs: $err'),
                ),
                const SizedBox(height: 32),

                // Earned Certificates Showcase
                Text('Earned Kingdom Certificates', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                certificatesAsync.when(
                  data: (certs) {
                    if (certs.isEmpty) {
                      return const Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text('Complete 100% of a program\'s curriculum and pass all quizzes to automatically earn your verifiable certificate!'),
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: certs.length,
                      itemBuilder: (context, index) {
                        final cert = certs[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: const Icon(Icons.verified, color: AppTheme.primaryGold, size: 36),
                            title: Text(cert.programTitleSnapshot, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('Code: ${cert.verificationCode} · Issued: ${cert.issuedAt.toIso8601String().split("T")[0]}'),
                            trailing: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.surfaceNavy),
                              onPressed: () => context.go('/verify/${cert.verificationCode}'),
                              icon: const Icon(Icons.qr_code_scanner, color: AppTheme.primaryGold, size: 18),
                              label: const Text('Verify / Preview'),
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Text('Error loading certificates: $err'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
