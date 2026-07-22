import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/auth/models/mentor_application.dart';
import 'package:kingdommentor_app/features/auth/providers/profile_provider.dart';
import 'package:go_router/go_router.dart';

class AdminVerificationQueueScreen extends ConsumerStatefulWidget {
  const AdminVerificationQueueScreen({super.key});

  @override
  ConsumerState<AdminVerificationQueueScreen> createState() => _AdminVerificationQueueScreenState();
}

class _AdminVerificationQueueScreenState extends ConsumerState<AdminVerificationQueueScreen> {
  final _rejectionController = TextEditingController();

  @override
  void dispose() {
    _rejectionController.dispose();
    super.dispose();
  }

  Future<void> _reviewApplication(MentorApplication app, bool approved) async {
    String? rejectionReason;
    if (!approved) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppTheme.cardNavy,
          title: const Text('Reject Mentor Application'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Please state the reason for rejecting this application:'),
              const SizedBox(height: 12),
              TextField(
                controller: _rejectionController,
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'e.g., Incomplete ministry credentials provided.'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Reject Application'),
            ),
          ],
        ),
      );

      if (confirm != true) return;
      rejectionReason = _rejectionController.text.trim();
    }

    try {
      final repo = ref.read(profileRepositoryProvider);
      await repo.reviewMentorApplication(
        applicationId: app.id,
        approved: approved,
        rejectionReason: rejectionReason,
      );

      ref.refresh(pendingApplicationsProvider);
      ref.refresh(currentUserProfileProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(approved ? 'Application Approved!' : 'Application Rejected.'),
            backgroundColor: approved ? AppTheme.successGreen : AppTheme.errorRed,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Action failed: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingAppsAsync = ref.watch(pendingApplicationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Verification Queue'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/profile'),
        ),
      ),
      body: pendingAppsAsync.when(
        data: (apps) {
          if (apps.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle_outline, size: 64, color: AppTheme.successGreen),
                  const SizedBox(height: 16),
                  Text(
                    'No Pending Applications',
                    style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text('All mentor verification requests have been processed.', style: TextStyle(color: AppTheme.textMuted)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: apps.length,
            itemBuilder: (context, index) {
              final app = apps[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Application ID: ${app.id.substring(0, 8)}...',
                            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryGold),
                          ),
                          Text(
                            'Submitted: ${app.submittedAt.toIso8601String().split('T')[0]}',
                            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                          ),
                        ],
                      ),
                      const Divider(height: 24, color: Colors.white10),
                      Text('Website / Social: ${app.ministryWebsiteOrSocial}', style: const TextStyle(color: AppTheme.textLight)),
                      const SizedBox(height: 4),
                      Text('ID Document URL: ${app.idDocumentUrl}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                      if (app.recommendationLetterUrl != null) ...[
                        const SizedBox(height: 4),
                        Text('Rec Letter: ${app.recommendationLetterUrl}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(foregroundColor: AppTheme.errorRed, side: const BorderSide(color: AppTheme.errorRed)),
                            onPressed: () => _reviewApplication(app, false),
                            icon: const Icon(Icons.close),
                            label: const Text('Reject'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successGreen, foregroundColor: Colors.white),
                            onPressed: () => _reviewApplication(app, true),
                            icon: const Icon(Icons.check),
                            label: const Text('Approve'),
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
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
