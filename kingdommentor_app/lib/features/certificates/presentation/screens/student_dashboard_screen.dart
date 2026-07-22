import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/core/widgets/shimmer_loading.dart';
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
        title: const Text('Discipleship Dashboard'),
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
                if (isDesktop)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'My Discipleship Overview',
                              style: GoogleFonts.outfit(fontSize: 30, fontWeight: FontWeight.w800, color: AppTheme.textLight),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Track your enrolled cohorts, access learning curriculum, and download earned certificates.',
                              style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 14, height: 1.4),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        onPressed: () => context.go('/discovery'),
                        icon: const Icon(Icons.search),
                        label: const Text('Explore Programs'),
                      ),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My Discipleship Overview',
                        style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textLight),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Track your enrolled cohorts, access learning curriculum, and download earned certificates.',
                        style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 13, height: 1.4),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: () => context.go('/discovery'),
                        icon: const Icon(Icons.search),
                        label: const Text('Explore Programs'),
                      ),
                    ],
                  ),
                const SizedBox(height: 24),

                // Metrics Row
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppTheme.cardNavy,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.glassBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.class_, color: AppTheme.primaryGold, size: 28),
                            const SizedBox(height: 10),
                            enrolledAsync.when(
                              data: (p) => Text('${p.length}', style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w800)),
                              loading: () => const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryGold)),
                              error: (_, __) => Text('0', style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w800)),
                            ),
                            const SizedBox(height: 4),
                            Text('Enrolled Cohorts', style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppTheme.cardNavy,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.glassBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.workspace_premium, color: AppTheme.successGreen, size: 28),
                            const SizedBox(height: 10),
                            certificatesAsync.when(
                              data: (c) => Text('${c.length}', style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w800)),
                              loading: () => const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryGold)),
                              error: (_, __) => Text('0', style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w800)),
                            ),
                            const SizedBox(height: 4),
                            Text('Earned Certificates', style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Active Enrolled Programs Section
                Text('Active Discipleship Cohorts', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                enrolledAsync.when(
                  data: (programs) {
                    if (programs.isEmpty) {
                      return RichEmptyState(
                        icon: Icons.auto_stories,
                        title: 'No Active Cohorts Yet',
                        subtitle: 'Enroll in a discipleship program led by verified Kingdom ministers to see your cohorts here.',
                        ctaLabel: 'Browse Discipleship Programs',
                        onCta: () => context.go('/discovery'),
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor: AppTheme.primaryGold,
                                      child: const Icon(Icons.school, color: Colors.black, size: 20),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            prog.title,
                                            style: GoogleFonts.outfit(fontSize: 17, fontWeight: FontWeight.bold, color: AppTheme.textLight),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Led by ${prog.mentorName ?? "Kingdom Mentor"} · ${prog.durationWeeks} Weeks',
                                            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    OutlinedButton.icon(
                                      onPressed: () => context.go('/community/${prog.id}'),
                                      icon: const Icon(Icons.forum, size: 15),
                                      label: const Text('Community'),
                                    ),
                                    ElevatedButton.icon(
                                      onPressed: () => context.go('/curriculum/${prog.id}'),
                                      icon: const Icon(Icons.play_circle, size: 15),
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
                  loading: () => Column(
                    children: List.generate(3, (_) => const Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: ShimmerBox(height: 80, borderRadius: 16),
                    )),
                  ),
                  error: (err, _) => RichEmptyState(
                    icon: Icons.wifi_off,
                    iconColor: AppTheme.errorRed,
                    title: 'Could Not Load Programs',
                    subtitle: 'Please check your connection and try again.',
                  ),
                ),
                const SizedBox(height: 32),

                // Earned Certificates Showcase
                Text('Verifiable Kingdom Certificates', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                certificatesAsync.when(
                  data: (certs) {
                    if (certs.isEmpty) {
                      return RichEmptyState(
                        icon: Icons.workspace_premium,
                        iconColor: AppTheme.successGreen,
                        title: 'No Certificates Yet',
                        subtitle: 'Complete 100% of a program\'s curriculum to automatically earn your verifiable Kingdom certificate with QR code validation.',
                        ctaLabel: 'Start a Program',
                        onCta: () => context.go('/discovery'),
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
                            leading: const Icon(Icons.verified, color: AppTheme.primaryGold, size: 32),
                            title: Text(cert.programTitleSnapshot, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            subtitle: Text('Code: ${cert.verificationCode} · Issued: ${cert.issuedAt.toIso8601String().split("T")[0]}', style: const TextStyle(fontSize: 12)),
                            trailing: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.surfaceNavy),
                              onPressed: () => context.go('/verify/${cert.verificationCode}'),
                              icon: const Icon(Icons.qr_code_scanner, color: AppTheme.primaryGold, size: 16),
                              label: const Text('Verify'),
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () => Column(
                    children: List.generate(2, (_) => const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: ShimmerBox(height: 72, borderRadius: 12),
                    )),
                  ),
                  error: (err, _) => const RichEmptyState(
                    icon: Icons.wifi_off,
                    iconColor: AppTheme.errorRed,
                    title: 'Could Not Load Certificates',
                    subtitle: 'Please try again later.',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
