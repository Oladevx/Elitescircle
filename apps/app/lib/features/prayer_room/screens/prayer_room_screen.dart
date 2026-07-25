import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/features/moderation/widgets/report_dialog.dart';
import 'package:kingdom_mentor_app/features/prayer_room/models/prayer_request.dart';
import 'package:kingdom_mentor_app/features/prayer_room/models/prayer_response.dart';
import 'package:kingdom_mentor_app/features/prayer_room/repositories/prayer_room_repository.dart';
import 'package:kingdom_mentor_app/features/prayer_room/widgets/create_prayer_dialog.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_button.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_snackbar.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_text_field.dart';
import 'package:kingdom_mentor_app/state/auth/auth_providers.dart';
import 'package:kingdom_mentor_app/state/auth/auth_state.dart';

final prayerRequestsProvider = FutureProvider<List<PrayerRequest>>((ref) async {
  final repo = PrayerRoomRepository();
  return repo.fetchPrayerRequests();
});

class PrayerRoomScreen extends ConsumerStatefulWidget {
  const PrayerRoomScreen({super.key});

  @override
  ConsumerState<PrayerRoomScreen> createState() => _PrayerRoomScreenState();
}

class _PrayerRoomScreenState extends ConsumerState<PrayerRoomScreen> {
  final Set<String> _prayedRequestIds = {};

  void _openCreateDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const CreatePrayerDialog(),
    );
    if (result == true) {
      ref.invalidate(prayerRequestsProvider);
    }
  }

  void _showResponsesModal(PrayerRequest request, String userRole) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (context) => _PrayerResponsesSheet(request: request, userRole: userRole),
    );
  }

  @override
  Widget build(BuildContext context) {
    final requestsAsync = ref.watch(prayerRequestsProvider);
    final authState = ref.watch(authStateNotifierProvider);
    final userRole = authState is Authenticated ? authState.role : 'student';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Global Prayer Room'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(prayerRequestsProvider),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateDialog,
        icon: const Icon(Icons.volunteer_activism_rounded),
        label: const Text('Submit Intent'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Banner
            Card(
              elevation: 0,
              color: Colors.purple.shade50,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                side: BorderSide(color: Colors.purple.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    const Icon(Icons.volunteer_activism, size: 40, color: Colors.purple),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Platform-Wide Prayer Wall',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.purple.shade900,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Submit prayer intents with DB-enforced anonymity. Mentors and fellow executives stand with you in faith.',
                            style: TextStyle(color: Colors.purple.shade900, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            requestsAsync.when(
              data: (requests) {
                if (requests.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.xxl),
                      child: Text('No prayer requests posted yet. Be the first to share!'),
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: requests.length,
                  separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final req = requests[index];
                    final hasPrayed = _prayedRequestIds.contains(req.id);

                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: req.isAnonymous
                                      ? Colors.purple.shade100
                                      : Theme.of(context).colorScheme.primaryContainer,
                                  child: Icon(
                                    req.isAnonymous ? Icons.lock_outline_rounded : Icons.person_rounded,
                                    size: 16,
                                    color: req.isAnonymous
                                        ? Colors.purple.shade900
                                        : Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  req.authorName,
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                if (req.isAnonymous) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.purple.shade100,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'ANONYMOUS',
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.purple.shade900,
                                      ),
                                    ),
                                  ),
                                ],
                                const Spacer(),

                                // Report Button (Loop 26 Integration)
                                IconButton(
                                  icon: const Icon(Icons.flag_outlined, size: 18, color: Colors.red),
                                  tooltip: 'Report Request',
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (context) => ReportDialog(
                                        targetType: 'discussion',
                                        targetId: req.id,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),

                            Text(
                              req.title,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(req.body),
                            const SizedBox(height: AppSpacing.md),

                            // Actions Bar
                            Row(
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      if (hasPrayed) {
                                        _prayedRequestIds.remove(req.id);
                                      } else {
                                        _prayedRequestIds.add(req.id);
                                        ECSnackbar.show(context, message: '🙏 You stood in prayer for this request!');
                                      }
                                    });
                                  },
                                  icon: Icon(
                                    hasPrayed ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                    color: hasPrayed ? Colors.red : Theme.of(context).colorScheme.primary,
                                    size: 18,
                                  ),
                                  label: Text(
                                    hasPrayed ? 'Praying Along' : 'Pray Along',
                                    style: TextStyle(
                                      color: hasPrayed ? Colors.red : Theme.of(context).colorScheme.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                TextButton.icon(
                                  onPressed: () => _showResponsesModal(req, userRole),
                                  icon: const Icon(Icons.forum_outlined, size: 18),
                                  label: Text('${req.responseCount} Mentor Responses'),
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
              error: (err, stack) => Text('Error loading prayer requests: $err'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrayerResponsesSheet extends StatefulWidget {
  const _PrayerResponsesSheet({required this.request, required this.userRole});
  final PrayerRequest request;
  final String userRole;

  @override
  State<_PrayerResponsesSheet> createState() => _PrayerResponsesSheetState();
}

class _PrayerResponsesSheetState extends State<_PrayerResponsesSheet> {
  final _responseController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _responseController.dispose();
    super.dispose();
  }

  Future<void> _submitResponse() async {
    final body = _responseController.text.trim();
    if (body.isEmpty) return;

    setState(() => _isSubmitting = true);

    try {
      final repo = PrayerRoomRepository();
      await repo.createPrayerResponse(requestId: widget.request.id, body: body);
      _responseController.clear();
      if (mounted) {
        Navigator.pop(context);
        ECSnackbar.show(context, message: 'Encouragement posted to prayer wall!');
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(context, message: 'Failed to post response: $e', type: ECSnackbarType.error);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMentorOrAdmin = widget.userRole == 'mentor' || widget.userRole == 'admin';

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Mentor Prayer Responses',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(widget.request.title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: AppSpacing.sm),

          if (isMentorOrAdmin) ...[
            ECTextField(
              controller: _responseController,
              hint: 'Write a word of encouragement or prayer declaration...',
              maxLines: 3,
            ),
            const SizedBox(height: AppSpacing.md),
            ECButton(
              label: 'Post Mentor Encouragement',
              isLoading: _isSubmitting,
              onPressed: _submitResponse,
            ),
            const SizedBox(height: AppSpacing.lg),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              color: Colors.purple.shade50,
              child: const Text(
                'Mentor prayer responses and declarations will appear here.',
                style: TextStyle(color: Colors.purple, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ],
      ),
    );
  }
}
