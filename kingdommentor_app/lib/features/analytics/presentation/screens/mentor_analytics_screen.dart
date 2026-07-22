import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/analytics/providers/analytics_provider.dart';
import 'package:go_router/go_router.dart';

class MentorAnalyticsScreen extends ConsumerWidget {
  const MentorAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(mentorPerformanceAnalyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mentor Performance Analytics'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/profile'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ministry Impact & Performance', style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.bold, color: AppTheme.textLight)),
                const SizedBox(height: 8),
                Text('Track your net earnings breakdown (90%), active cohort size, and student curriculum completion rates.', style: GoogleFonts.inter(color: AppTheme.textMuted)),
                const SizedBox(height: 24),

                analyticsAsync.when(
                  data: (analytics) {
                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Icon(Icons.monetization_on, color: AppTheme.successGreen, size: 28),
                                      const SizedBox(height: 12),
                                      Text('\$${analytics.netEarnings.toStringAsFixed(2)}', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      const Text('Net Earnings Reserved (90%)', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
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
                                      const Icon(Icons.groups, color: AppTheme.primaryGold, size: 28),
                                      const SizedBox(height: 12),
                                      Text('${analytics.totalStudentsEnrolled}', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      const Text('Total Students Enrolled', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Icon(Icons.school, color: AppTheme.accentPurple, size: 28),
                                      const SizedBox(height: 12),
                                      Text('${analytics.activeProgramsCount}', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      const Text('Active Mentorship Programs', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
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
                                      const Icon(Icons.analytics, color: AppTheme.warningAmber, size: 28),
                                      const SizedBox(height: 12),
                                      Text('${analytics.curriculumCompletionRate.toStringAsFixed(1)}%', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      const Text('Avg Curriculum Completion Rate', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('Error loading mentor analytics: $err')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
