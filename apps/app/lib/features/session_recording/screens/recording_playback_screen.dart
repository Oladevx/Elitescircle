import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/live_sessions/models/live_session.dart';
import 'package:elites_circle_app/features/live_sessions/repositories/live_sessions_repository.dart';
import 'package:elites_circle_app/features/session_recording/repositories/session_recording_repository.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';

final sessionRecordingsListProvider =
    FutureProvider<List<LiveSession>>((ref) async {
  final repo = LiveSessionsRepository();
  return repo.fetchLiveSessions();
});

class RecordingPlaybackScreen extends ConsumerStatefulWidget {
  const RecordingPlaybackScreen({super.key});

  @override
  ConsumerState<RecordingPlaybackScreen> createState() =>
      _RecordingPlaybackScreenState();
}

class _RecordingPlaybackScreenState
    extends ConsumerState<RecordingPlaybackScreen> {
  String? _activeSignedUrl;
  bool _isLoadingSignedUrl = false;

  Future<void> _playRecording(LiveSession session) async {
    setState(() => _isLoadingSignedUrl = true);

    try {
      final repo = SessionRecordingRepository();
      final signedUrl = await repo.fetchSignedRecordingUrl(session.id);
      setState(() => _activeSignedUrl = signedUrl);

      if (mounted) {
        ECSnackbar.show(
          context,
          message:
              '🔒 Enrollment verified! Signed R2 URL generated (expires in 15 minutes).',
        );
      }
    } catch (e) {
      if (mounted) {
        ECSnackbar.show(
          context,
          message:
              'Access denied: You must be actively enrolled to stream session recordings.',
          type: ECSnackbarType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingSignedUrl = false);
    }
  }

  Future<void> _simulateRecordingFailure(LiveSession session) async {
    final repo = SessionRecordingRepository();
    await repo.simulateMidSessionFailure(
      session.id,
      'Network socket timeout between Jitsi recorder and R2 bucket stream.',
    );
    ref.invalidate(sessionRecordingsListProvider);
    if (mounted) {
      ECSnackbar.show(
        context,
        message:
            '⚠️ RECORDING FAILED ALERT: Mentor host notified via in-app alert & email.',
        type: ECSnackbarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final recordingsAsync = ref.watch(sessionRecordingsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cohort Session Recording Vault'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(sessionRecordingsListProvider),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.video_library_rounded,
                    size: 28, color: Colors.purple),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Opt-In Session Recording Vault',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Enrollment-scoped video playback with 15-minute signed R2 URLs (Loop 19 pattern). Mid-session failure alerts protect against lost stream data.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Active Signed URL Player Box
            if (_activeSignedUrl != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.play_circle_fill_rounded,
                        size: 64, color: Colors.purple),
                    const SizedBox(height: AppSpacing.md),
                    const Text(
                      'Streaming DRM Protected Session Recording',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _activeSignedUrl!.length > 32
                          ? '${_activeSignedUrl!.substring(0, 32)}•••masked•••'
                          : '•••masked stream URL•••',
                      style:
                          const TextStyle(color: Colors.white60, fontSize: 10),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton.icon(
                      onPressed: () => setState(() => _activeSignedUrl = null),
                      icon:
                          const Icon(Icons.close_rounded, color: Colors.white),
                      label: const Text('Close Stream',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],

            recordingsAsync.when(
              data: (sessions) {
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: sessions.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final s = sessions[index];
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        side: BorderSide(
                          color: Theme.of(context)
                              .colorScheme
                              .outlineVariant
                              .withValues(alpha: 0.5),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.movie_rounded,
                                    size: 20, color: Colors.purple),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    s.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade100,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'R2 READY (15M SIGNED)',
                                    style: TextStyle(
                                      color: Colors.green.shade900,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            const Text(
                                'Duration: 58 mins • Cloudflare R2 Storage (Encryption at Rest)'),
                            const SizedBox(height: AppSpacing.md),
                            Row(
                              children: [
                                Expanded(
                                  child: ECButton(
                                    label: 'Stream Recording (Signed URL)',
                                    isLoading: _isLoadingSignedUrl,
                                    onPressed: () => _playRecording(s),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                if (kDebugMode)
                                  TextButton.icon(
                                    onPressed: () => _simulateRecordingFailure(s),
                                    icon: const Icon(Icons.error_outline_rounded,
                                        size: 16, color: Colors.red),
                                    label: const Text('Simulate Failure',
                                        style: TextStyle(
                                            color: Colors.red, fontSize: 12)),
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
              error: (err, stack) => Text('Error loading recordings: $err'),
            ),
          ],
        ),
      ),
    );
  }
}
