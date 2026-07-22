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
            icon: const Icon(Icons.explore, color: AppTheme.primaryGold),
            tooltip: 'Browse Catalog',
            onPressed: () => context.go('/discovery'),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => context.go('/profile'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isDesktop ? 32 : 16),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1050),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'My Discipleship Overview',
                          style: GoogleFonts.outfit(fontSize: 30, fontWeight: FontWeight.extrabold, color: AppTheme.textLight),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Track your enrolled cohorts, access learning curriculum, and download earned certificates.',
                          style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 14),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () => context.go('/discovery'),
                      icon: const Icon(Icons.search),
                      label: const Text('Explore Programs'),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Metrics Row
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: AppTheme.cardNavy,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.glassBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.class_, color: AppTheme.primaryGold, size: 32),
                            const SizedBox(height: 12),
                            enrolledAsync.when(
                              data: (p) => Text('${p.length}', style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.extrabold)),
                              loading: () => const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryGold)),
                              error: (_, __) => Text('0', style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.extrabold)),
                            ),
                            const SizedBox(height: 4),
                            const Text('Enrolled Cohorts', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: AppTheme.cardNavy,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.glassBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.workspace_premium, color: AppTheme.successGreen, size: 32),
                            const SizedBox(height: 12),
                            certificatesAsync.when(
                              data: (c) => Text('${c.length}', style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.extrabold)),
                              loading: () => const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryGold)),
                              error: (_, __) => Text('0', style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.extrabold)),
                            ),
                            const SizedBox(height: 4),
                            const Text('Earned Kingdom Certificates', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Active Enrolled Programs Section
                Text('Active Discipleship Cohorts', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                enrolledAsync.when(
                  data: (programs) {
                    if (programs.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceNavy,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.glassBorder),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.auto_stories, size: 56, color: AppTheme.primaryGold),
                            const SizedBox(height: 16),
                            Text(
                              'Start Your Discipleship Journey',
                              style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textLight),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'You are not currently enrolled in any active mentorship cohorts. Discover programs led by verified ministry leaders worldwide.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(color: AppTheme.textMuted, height: 1.5),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton.icon(
                              onPressed: () => context.go('/discovery'),
                              icon: const Icon(Icons.explore),
                              label: const Text('Browse Discipleship Catalog'),
                            ),
                          ],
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
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: AppTheme.primaryGold,
                                  child: const Icon(Icons.school, color: Colors.black),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(prog.title, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text('Led by ${prog.mentorName ?? "Kingdom Mentor"} · ${prog.durationWeeks} Weeks', style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                                    ],
                                  ),
                                ),
                                Wrap(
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
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primaryGold)),
                  error: (err, _) => Text('Error loading enrolled programs: $err'),
                ),
                const SizedBox(height: 32),

                // Earned Certificates Showcase
                Text('Verifiable Kingdom Certificates', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                certificatesAsync.when(
                  data: (certs) {
                    if (certs.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceNavy,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.glassBorder),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.verified, color: AppTheme.primaryGold, size: 40),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Text(
                                'Complete 100% of a program\'s curriculum and pass all quizzes to automatically earn your verifiable kingdom certificate with QR code validation.',
                                style: GoogleFonts.inter(color: AppTheme.textMuted, height: 1.5),
                              ),
                            ),
                          ],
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
                  loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primaryGold)),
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
