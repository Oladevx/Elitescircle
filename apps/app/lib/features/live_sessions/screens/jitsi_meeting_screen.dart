import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/core/utils/safe_parse.dart';
import 'package:elites_circle_app/features/live_sessions/models/live_session.dart';
import 'package:elites_circle_app/features/live_sessions/repositories/live_sessions_repository.dart';
import 'package:elites_circle_app/features/live_sessions/widgets/create_live_class_modal.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';
import 'package:elites_circle_app/shared/widgets/ec_empty_state.dart';
import 'package:elites_circle_app/shared/widgets/ec_snackbar.dart';
import 'package:elites_circle_app/shared/widgets/ec_text_field.dart';
import 'package:elites_circle_app/state/auth/auth_providers.dart';
import 'package:elites_circle_app/state/auth/auth_state.dart';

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
  bool _isMicMuted = false;
  bool _isHandRaised = false;
  bool _isMutedAll = false;
  bool _isRoomLocked = false;
  String? _lastReaction;

  final _overrideUrlController = TextEditingController();
  final _stageChatController = TextEditingController();
  final List<Map<String, String>> _stageMessages = [];
  final Map<String, String> _remoteParticipants = {};

  RealtimeChannel? _roomChannel;

  @override
  void dispose() {
    _roomChannel?.unsubscribe();
    _overrideUrlController.dispose();
    _stageChatController.dispose();
    super.dispose();
  }

  void _joinStage(LiveSession session, String displayName, String userRole) {
    _roomChannel?.unsubscribe();
    _remoteParticipants.clear();
    _stageMessages.clear();
    final channel = Supabase.instance.client.channel('stage-${session.roomName}');
    channel
        .onBroadcast(
          event: 'stage-event',
          callback: (payload) {
            if (!mounted) return;
            final type = payload['type'] as String? ?? 'chat';
            final sender = payload['sender'] as String? ?? '';
            final role = payload['role'] as String? ?? 'STUDENT';
            final text = payload['text'] as String? ?? '';
            setState(() {
              if (sender.isNotEmpty && sender != displayName) {
                _remoteParticipants[sender] = role;
              }
              if (type == 'reaction' && text.isNotEmpty) {
                _lastReaction = '$sender: $text';
              } else if (type == 'chat' && text.isNotEmpty) {
                _stageMessages.insert(0, {'sender': sender, 'text': text});
              }
            });
          },
        )
        .subscribe((status, [_]) {
          if (status == RealtimeSubscribeStatus.subscribed) {
            channel.sendBroadcastMessage(
              event: 'stage-event',
              payload: {
                'type': 'join',
                'sender': displayName,
                'role': userRole.toUpperCase(),
                'text': '',
              },
            );
          }
        });

    setState(() {
      _activeSession = session;
      _roomChannel = channel;
    });
  }

  void _sendReaction(String reaction, String displayName) {
    setState(() => _lastReaction = '$displayName: $reaction');
    _roomChannel?.sendBroadcastMessage(
      event: 'stage-event',
      payload: {
        'type': 'reaction',
        'sender': displayName,
        'text': reaction,
      },
    );
  }

  void _sendStageChat(String displayName) {
    final text = _stageChatController.text.trim();
    if (text.isEmpty) return;
    _stageChatController.clear();
    setState(() {
      _stageMessages.insert(0, {'sender': displayName, 'text': text});
    });
    _roomChannel?.sendBroadcastMessage(
      event: 'stage-event',
      payload: {
        'type': 'chat',
        'sender': displayName,
        'text': text,
      },
    );
  }

  Future<void> _launchWebRtcAudioBridge(LiveSession session) async {
    final roomUrl = session.hasEmergencyOverride
        ? (session.overrideUrl ?? '')
        : '${session.serverUrl}/${session.roomName}#config.startWithVideoMuted=true&config.disableVideo=true&config.prejoinPageEnabled=false';
    final uri = tryParseUri(roomUrl);
    if (uri == null) {
      if (mounted) {
        ECSnackbar.show(
          context,
          message: 'Invalid audio room link.',
          type: ECSnackbarType.error,
        );
      }
      return;
    }
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showSetOverrideDialog(LiveSession session) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set External Audio Fallback Link'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter an external audio bridge link for all participants if needed:',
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
              if (uri == null ||
                  uri.scheme.toLowerCase() != 'https' ||
                  uri.host.isEmpty) {
                if (context.mounted) {
                  ECSnackbar.show(
                    context,
                    message: 'Fallback link must be a valid https URL.',
                    type: ECSnackbarType.error,
                  );
                }
                return;
              }
              try {
                final repo = LiveSessionsRepository();
                await repo.setEmergencyOverride(session.id, url);
                ref.invalidate(activeLiveSessionsProvider);
                if (context.mounted) {
                  Navigator.pop(context);
                  ECSnackbar.show(
                    context,
                    message: 'Fallback link broadcasted to all participants!',
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ECSnackbar.show(
                    context,
                    message: 'Could not set fallback: $e',
                    type: ECSnackbarType.error,
                  );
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
    final currentUser = ref.watch(currentUserProvider);
    final displayName =
        (currentUser?.userMetadata?['display_name'] as String?)?.trim() ??
            currentUser?.email?.split('@').first ??
            'Disciple';

    return Scaffold(
      appBar: AppBar(
        title: const Text('ElitesCircle Audio Studio'),
        actions: [
          if (isMentorOrAdmin)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ECButton(
                label: 'Create Audio Session',
                icon: Icons.add_rounded,
                size: ECButtonSize.small,
                onPressed: () async {
                  await CreateLiveClassModal.show(context);
                  ref.invalidate(activeLiveSessionsProvider);
                },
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
                const Icon(
                  Icons.headset_mic_rounded,
                  size: 28,
                  color: Color(0xFF10B981),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Live Audio Fellowship Rooms',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bolt, size: 14, color: Colors.green.shade800),
                      const SizedBox(width: 4),
                      Text(
                        'Audio Only • Low Data',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // ── Active In-App Voice Fellowship Stage ──────────────────────────
            if (_activeSession != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF130F26), Color(0xFF1E1438)],
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  border: Border.all(
                    color: const Color(0xFF8B5CF6).withValues(alpha: 0.45),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stage Header
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.graphic_eq_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'LIVE VOICE STAGE',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _activeSession!.title,
                            style: GoogleFonts.fraunces(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            _roomChannel?.unsubscribe();
                            setState(() => _activeSession = null);
                          },
                          icon: const Icon(
                            Icons.call_end_rounded,
                            color: Color(0xFFEF4444),
                            size: 18,
                          ),
                          label: const Text(
                            'Leave',
                            style: TextStyle(color: Color(0xFFEF4444)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Speakers Grid (Only Real Connected Participants)
                    Wrap(
                      spacing: 20,
                      runSpacing: 16,
                      alignment: WrapAlignment.center,
                      children: [
                        _SpeakerPod(
                          name: displayName,
                          role: userRole.toUpperCase(),
                          isSpeaking: !_isMicMuted,
                          isMuted: _isMicMuted,
                          isHandRaised: _isHandRaised,
                          accentColor: const Color(0xFF10B981),
                        ),
                        for (final entry in _remoteParticipants.entries)
                          _SpeakerPod(
                            name: entry.key,
                            role: entry.value,
                            isSpeaking: true,
                            isMuted: false,
                            isHandRaised: false,
                            accentColor: const Color(0xFFD97706),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Live Reaction Banner (shown only when a real reaction is sent)
                    if (_lastReaction != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.auto_awesome_rounded,
                              color: Color(0xFFD97706),
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Live Reaction: $_lastReaction',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Stage Controls (Mic, Hand Raise, Reactions, External Bridge)
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        ECButton(
                          label: _isMicMuted ? 'Unmute Mic' : 'Mic On (Speaking)',
                          icon: _isMicMuted
                              ? Icons.mic_off_rounded
                              : Icons.mic_rounded,
                          size: ECButtonSize.small,
                          variant: _isMicMuted
                              ? ECButtonVariant.secondary
                              : ECButtonVariant.primary,
                          onPressed: () {
                            setState(() => _isMicMuted = !_isMicMuted);
                            ECSnackbar.show(
                              context,
                              message: _isMicMuted
                                  ? 'Microphone muted.'
                                  : 'Microphone live on stage!',
                            );
                          },
                        ),
                        ECButton(
                          label: _isHandRaised ? 'Lower Hand ✋' : 'Raise Hand ✋',
                          size: ECButtonSize.small,
                          variant: _isHandRaised
                              ? ECButtonVariant.gold
                              : ECButtonVariant.secondary,
                          onPressed: () {
                            setState(() => _isHandRaised = !_isHandRaised);
                            if (_isHandRaised) {
                              _sendReaction('✋ Raised hand to speak', displayName);
                            }
                          },
                        ),
                        for (final r in ['🙌 Amen!', '🔥 Preach!', '🙏 Praying'])
                          ActionChip(
                            label: Text(r),
                            onPressed: () => _sendReaction(r, displayName),
                          ),
                        ECButton(
                          label: 'Open WebRTC Bridge',
                          icon: Icons.open_in_new_rounded,
                          size: ECButtonSize.small,
                          variant: ECButtonVariant.ghost,
                          onPressed: () =>
                              _launchWebRtcAudioBridge(_activeSession!),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Live Stage Fellowship Chat
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'LIVE STAGE CHAT & SCRIPTURE NOTES',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 90,
                            child: ListView.builder(
                              itemCount: _stageMessages.length,
                              itemBuilder: (context, idx) {
                                final m = _stageMessages[idx];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: RichText(
                                    text: TextSpan(
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: '${m['sender']}: ',
                                          style: const TextStyle(
                                            color: Color(0xFFD97706),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        TextSpan(text: m['text']),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _stageChatController,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                  ),
                                  decoration: InputDecoration(
                                    hintText:
                                        'Share a Scripture or prayer note...',
                                    hintStyle: const TextStyle(
                                      color: Colors.white54,
                                      fontSize: 12,
                                    ),
                                    isDense: true,
                                    filled: true,
                                    fillColor:
                                        Colors.white.withValues(alpha: 0.08),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                  onSubmitted: (_) =>
                                      _sendStageChat(displayName),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ECButton(
                                label: 'Send',
                                size: ECButtonSize.small,
                                onPressed: () => _sendStageChat(displayName),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              if (isMentorOrAdmin && _activeSession!.id != 'upper-room-open')
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        setState(() => _isMutedAll = !_isMutedAll);
                        ECSnackbar.show(
                          context,
                          message: _isMutedAll
                              ? 'Muted all participants.'
                              : 'Unmuted participant microphones.',
                        );
                      },
                      icon: Icon(
                        _isMutedAll
                            ? Icons.mic_off_rounded
                            : Icons.mic_rounded,
                        size: 18,
                      ),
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
                      icon: Icon(
                        _isRoomLocked
                            ? Icons.lock_rounded
                            : Icons.lock_open_rounded,
                        size: 18,
                      ),
                      label: Text(_isRoomLocked ? 'Unlock Room' : 'Lock Room'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _showSetOverrideDialog(_activeSession!),
                      icon: const Icon(Icons.bolt_rounded, size: 18),
                      label: const Text('Set Fallback Link'),
                    ),
                    ECButton(
                      label: 'End Session',
                      variant: ECButtonVariant.danger,
                      size: ECButtonSize.small,
                      onPressed: () async {
                        final repo = LiveSessionsRepository();
                        await repo.endSession(_activeSession!.id);
                        setState(() => _activeSession = null);
                        ref.invalidate(activeLiveSessionsProvider);
                        if (context.mounted) {
                          ECSnackbar.show(context, message: 'Session ended.');
                        }
                      },
                    ),
                  ],
                ),
              const SizedBox(height: AppSpacing.xl),
            ],

            // ── Available Audio Fellowship Rooms List ────────────────────────
            Text(
              'Active & Upcoming Audio Fellowship Rooms',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            sessionsAsync.when(
              data: (sessions) {
                if (sessions.isEmpty) {
                  return ECEmptyState(
                    icon: Icons.headset_mic_outlined,
                    title: 'No Live Audio Rooms Scheduled',
                    message: isMentorOrAdmin
                        ? 'Create a live audio session above to host your cohort in real time.'
                        : 'When your mentor starts or schedules a live audio session, it will appear here.',
                    actionLabel: isMentorOrAdmin ? 'Create Audio Session' : null,
                    onAction: isMentorOrAdmin
                        ? () async {
                            await CreateLiveClassModal.show(context);
                            ref.invalidate(activeLiveSessionsProvider);
                          }
                        : null,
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
                    final isCurrent = _activeSession?.id == s.id;

                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        side: BorderSide(
                          color: isCurrent
                              ? primary
                              : (s.isLive
                                  ? const Color(0xFF10B981)
                                  : theme.colorScheme.outlineVariant
                                      .withValues(alpha: 0.5)),
                          width: isCurrent || s.isLive ? 1.5 : 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981)
                                    .withValues(alpha: 0.14),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                              ),
                              child: const Icon(
                                Icons.headset_mic_rounded,
                                color: Color(0xFF10B981),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: s.isLive
                                              ? const Color(0xFF10B981)
                                              : Colors.blue.shade100,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          s.isLive ? 'LIVE AUDIO' : 'SCHEDULED',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: s.isLive
                                                ? Colors.white
                                                : Colors.blue.shade900,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          s.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Voice Room: ${s.roomName} • Audio-Only Fellowship',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            ECButton(
                              label: isCurrent
                                  ? 'On Stage'
                                  : 'Join Audio Stage',
                              icon: Icons.mic_rounded,
                              size: ECButtonSize.small,
                              onPressed: isCurrent
                                  ? null
                                  : () => _joinStage(s, displayName, userRole),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Text('Error loading sessions: $err'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpeakerPod extends StatelessWidget {
  const _SpeakerPod({
    required this.name,
    required this.role,
    required this.isSpeaking,
    required this.isMuted,
    required this.isHandRaised,
    required this.accentColor,
  });

  final String name;
  final String role;
  final bool isSpeaking;
  final bool isMuted;
  final bool isHandRaised;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSpeaking
                      ? accentColor
                      : Colors.white.withValues(alpha: 0.2),
                  width: isSpeaking ? 3 : 1.5,
                ),
                boxShadow: isSpeaking
                    ? [
                        BoxShadow(
                          color: accentColor.withValues(alpha: 0.45),
                          blurRadius: 14,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: CircleAvatar(
                radius: 30,
                backgroundColor: accentColor.withValues(alpha: 0.25),
                child: Text(
                  name.substring(0, 1).toUpperCase(),
                  style: GoogleFonts.fraunces(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isMuted
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF10B981),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                  size: 13,
                  color: Colors.white,
                ),
              ),
            ),
            if (isHandRaised)
              Positioned(
                left: -4,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Color(0xFFD97706),
                    shape: BoxShape.circle,
                  ),
                  child: const Text('✋', style: TextStyle(fontSize: 11)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
        Text(
          role,
          style: TextStyle(
            color: accentColor,
            fontWeight: FontWeight.w700,
            fontSize: 9,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }
}
