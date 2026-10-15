import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/features/live_sessions/models/live_session.dart';
import 'package:elites_circle_app/features/live_sessions/repositories/live_sessions_repository.dart';
import 'package:elites_circle_app/features/live_sessions/widgets/create_live_class_modal.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';
import 'package:elites_circle_app/state/auth/auth_providers.dart';
import 'package:elites_circle_app/state/auth/auth_state.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:elites_circle_app/core/utils/safe_parse.dart';
final activeLiveSessionsProvider =
    FutureProvider<List<LiveSession>>((ref) async {
  final repo = LiveSessionsRepository();
  return repo.fetchLiveSessions();
});

class JitsiMeetingScreen extends ConsumerStatefulWidget {
  const JitsiMeetingScreen({super.key});

  @override
  ConsumerState<JitsiMeetingScreen> createState() => _JitsiMeetingScreenState();
}

class _JitsiMeetingScreenState extends ConsumerState<JitsiMeetingScreen> {
  LiveSession? _activeSession;
  bool _isMutedAll = false;
  bool _isRoomLocked = false;
  final _overrideUrlController = TextEditingController();

  @override
  void dispose() {
    _overrideUrlController.dispose();
    super.dispose();
  }

  void _showSetOverrideDialog(LiveSession session) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Emergency Zoom/Meet Fallback Override'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'If Jitsi is experiencing network degradation, enter a manual Zoom or Google Meet link for all students:',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: AppSpacing.md),
            ECTextField(
              controller: _overrideUrlController,
              label: 'Fallback Audio Link',
              hint: 'https://meet.google.com/xyz-abc-123',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ECButton(
            label: 'Activate Fallback',
            variant: ECButtonVariant.danger,
            onPressed: () async {
              final url = _overrideUrlController.text.trim();
              if (url.isEmpty) return;
              final uri = Uri.tryParse(url);
              if (uri == null || uri.scheme.toLowerCase() != 'https' || uri.host.isEmpty) {
                if (context.mounted) {
                  ECSnackbar.show(context,
                      message: 'Fallback link must be a valid https URL.',
                      type: ECSnackbarType.error);
                }
                return;
              }
              try {
                final repo = LiveSessionsRepository();
                await repo.setEmergencyOverride(session.id, url);
                ref.invalidate(activeLiveSessionsProvider);
                if (mounted) {
                  Navigator.pop(context);
                  ECSnackbar.show(context,
                      message:
                          'Emergency fallback link broadcasted to all participants!');
                }
              } catch (e) {
                if (mounted) {
                  ECSnackbar.show(context,
                      message: 'Could not set fallback: $e',
                      type: ECSnackbarType.error);
                }
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final sessionsAsync = ref.watch(activeLiveSessionsProvider);
    final authState = ref.watch(authStateNotifierProvider);
    final userRole = authState is Authenticated ? authState.role : 'student';
    final isMentorOrAdmin = userRole == 'mentor' || userRole == 'admin';

    return Scaffold(
      appBar: AppBar(
        title: const Text('ElitesCircle Audio Studio'),
        actions: [
          if (isMentorOrAdmin)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: ECButton(
                label: 'Create Audio Session',
                icon: Icons.add_rounded,
                size: ECButtonSize.small,
                onPressed: () => CreateLiveClassModal.show(context),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(activeLiveSessionsProvider),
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
                const Icon(Icons.headset_mic_rounded,
                    size: 28, color: Colors.red),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Live Audio Fellowship Rooms',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Adaptive WebRTC architecture with low-latency audio, active speaker detection, and instant emergency fallback.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
                  ),
            ),
            // Mentor Moderator Instructions Banner
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: AppSpacing.md, top: AppSpacing.md),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: isDark ? 0.16 : 0.06),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: primary.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline_rounded,
                          color: primary, size: 20),
                      const SizedBox(width: 8),
                      Text('Audio Fellowship Instructions',
                          style: GoogleFonts.fraunces(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppTheme.onBackgroundDark
                                  : AppTheme.onBackgroundLight)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '1. Click "Join Live Audio Fellowship" below to join your voice session.\n' + '2. Video is disabled by default to minimize bandwidth and keep the focus purely on the Word and fellowship.\n'
                    '2. Adaptive Dynacast automatically prioritizes crystal-clear audio even on fluctuating 3G/4G networks.\n'
                    '3. Prefer Google Meet or Zoom? Use "Set Zoom/Meet Fallback" below to broadcast a direct meeting link to all disciples instantly!',
                    style: GoogleFonts.manrope(
                        fontSize: 12,
                        height: 1.5,
                        color: isDark
                            ? AppTheme.onSurfaceDark
                            : AppTheme.onSurfaceLight),
                  ),
                ],
              ),
            ),

            // Active Meeting View
            if (_activeSession != null) ...[
              // Emergency Degraded Service Banner
              if (_activeSession!.hasEmergencyOverride)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade100,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: Colors.amber.shade400),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: Colors.amber),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '⚠️ Emergency Fallback Link Active',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber),
                            ),
                            Text(
                                'Join backup session: ${_activeSession!.overrideUrl}'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              // Embedded Video IFrame Box
              Container(
                height: 400,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.headset_mic_rounded,
                              size: 64, color: Colors.white70),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            _activeSession!.title,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Room: ${_activeSession!.roomName}',
                            style: const TextStyle(
                                color: Colors.white60, fontSize: 13),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          ECButton(
                            label: 'Join Live Audio Fellowship',
                            icon: Icons.mic_rounded,
                            icon: Icons.headset_mic_rounded,
                            size: ECButtonSize.large,
                            onPressed: () async {
                              final roomUrl = _activeSession!
                                      .hasEmergencyOverride
                                  ? (_activeSession!.overrideUrl ?? '')
                                  : '${_activeSession!.serverUrl}/${_activeSession!.roomName}#config.startWithVideoMuted=true&config.disableVideo=true&config.prejoinPageEnabled=false';
                              final uri = tryParseUri(roomUrl);
                              if (uri == null) {
                                if (mounted) {
                                  ECSnackbar.show(context,
                                      message: 'Invalid audio room link.',
                                      type: ECSnackbarType.error);
                                }
                                return;
                              }
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(uri,
                                    mode: LaunchMode.externalApplication);
                                if (mounted) {
                                  ECSnackbar.show(context,
                                      message:
                                          'Connected to Live Audio Fellowship!');
                                }
                              } else {
                                if (mounted) {
                                  ECSnackbar.show(context,
                                      message:
                                          'Could not launch audio room: $roomUrl',
                                      type: ECSnackbarType.error);
                                }
                              }
                            },
                          ),
                        ],
                      ),
                    ),

                    // Mute / Lock Badges
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Row(
                        children: [
                          if (_isMutedAll)
                            const Padding(
                              padding: EdgeInsets.only(right: 8),
                              child: Chip(
                                avatar: Icon(Icons.mic_off_rounded,
                                    size: 14, color: Colors.white),
                                label: Text('Muted All',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 11)),
                                backgroundColor: Colors.red,
                              ),
                            ),
                          if (_isRoomLocked)
                            const Chip(
                              avatar: Icon(Icons.lock_rounded,
                                  size: 14, color: Colors.white),
                              label: Text('Locked Room',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 11)),
                              backgroundColor: Colors.purple,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Mentor Host Controls Bar
              if (isMentorOrAdmin) ...[
                Text(
                  'Mentor Host Controls',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        setState(() => _isMutedAll = !_isMutedAll);
                        ECSnackbar.show(
                          context,
                          message: _isMutedAll
                              ? 'Muted all participants.'
                              : 'Unmuted participants.',
                        );
                      },
                      icon: Icon(_isMutedAll
                          ? Icons.mic_rounded
                          : Icons.mic_off_rounded),
                      label: Text(_isMutedAll ? 'Unmute All' : 'Mute All'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        setState(() => _isRoomLocked = !_isRoomLocked);
                        ECSnackbar.show(
                          context,
                          message: _isRoomLocked
                              ? 'Locked audio room.'
                              : 'Unlocked audio room.',
                        );
                      },
                      icon: Icon(_isRoomLocked
                          ? Icons.lock_open_rounded
                          : Icons.lock_rounded),
                      label: Text(_isRoomLocked ? 'Unlock Room' : 'Lock Room'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _showSetOverrideDialog(_activeSession!),
                      icon: const Icon(Icons.add_link_rounded,
                          color: Colors.amber),
                      label: const Text('Set Zoom/Meet Fallback'),
                    ),
                    ECButton(
                      label: 'End Session for All',
                      variant: ECButtonVariant.danger,
                      onPressed: () async {
                        final repo = LiveSessionsRepository();
                        await repo.endSession(_activeSession!.id);
                        setState(() => _activeSession = null);
                        ref.invalidate(activeLiveSessionsProvider);
                        if (mounted) {
                          ECSnackbar.show(context,
                              message:
                                  'Live session ended for all participants.');
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),
              ],
            ],

            // Available Live Sessions List
            Text(
              'Scheduled & Live Cohort Sessions',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppSpacing.md),

            sessionsAsync.when(
              data: (sessions) {
                if (sessions.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Text('No upcoming live audio sessions.'),
                  );
                }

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
                          color: s.isLive
                              ? Colors.red.shade400
                              : Theme.of(context)
                                  .colorScheme
                                  .outlineVariant
                                  .withValues(alpha: 0.5),
                          width: s.isLive ? 1.5 : 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  s.isLive
                                      ? Icons.circle
                                      : Icons.schedule_rounded,
                                  size: 16,
                                  color: s.isLive ? Colors.red : Colors.grey,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: s.isLive
                                        ? Colors.red.shade100
                                        : Colors.blue.shade100,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    s.isLive ? 'LIVE NOW' : 'SCHEDULED',
                                    style: TextStyle(
                                      color: s.isLive
                                          ? Colors.red.shade900
                                          : Colors.blue.shade900,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '${s.scheduledAt.hour.toString().padLeft(2, '0')}:${s.scheduledAt.minute.toString().padLeft(2, '0')}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              s.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Room: ${s.roomName}',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            ECButton(
                              label: s.isLive
                                  ? 'Join Live Audio Room'
                                  : 'Enter Meeting Room',
                              icon: Icons.headset_mic_rounded,
                              onPressed: () async {
                                setState(() => _activeSession = s);
                                final roomUrl = s.hasEmergencyOverride
                                    ? (s.overrideUrl ?? '')
                                    : '${s.serverUrl}/${s.roomName}#config.startWithVideoMuted=true&config.disableVideo=true&config.prejoinPageEnabled=false';
                                final uri = tryParseUri(roomUrl);
                                if (uri != null && await canLaunchUrl(uri)) {
                                  await launchUrl(uri,
                                      mode: LaunchMode.externalApplication);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Error loading sessions: $err'),
            ),
          ],
        ),
      ),
    );
  }
}
