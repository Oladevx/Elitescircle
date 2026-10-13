import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:livekit_client/livekit_client.dart';

import 'package:elites_circle_app/features/calls/repositories/calls_repository.dart';

/// 1-on-1 AUDIO-ONLY call screen backed by LiveKit.
///
/// The room is joined with an audio-only publication: microphone on,
/// camera never requested. Works over low-bandwidth mobile data.
class AudioCallScreen extends StatefulWidget {
  const AudioCallScreen({
    required this.callId,
    super.key,
    this.repository,
  });

  final String callId;
  final CallsRepository? repository;

  @override
  State<AudioCallScreen> createState() => _AudioCallScreenState();
}

class _AudioCallScreenState extends State<AudioCallScreen> {
  late final CallsRepository _repository;
  // Audio-optimized room: adaptive bitrate + dynacast keeps voice clear on 3G.
  late final Room _room = Room(
    roomOptions: const RoomOptions(adaptiveStream: true, dynacast: true),
  );

  bool _connecting = true;
  bool _micMuted = false;
  bool _speakerOn = true;
  bool _remoteConnected = false;
  String? _error;

  Future<void> Function()? _cancelEventsListen;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? CallsRepository();
    // Subscribe BEFORE connect so we never miss the peer joining first.
    _cancelEventsListen = _room.events.listen(_handleEvent);
    _connect();
  }

  @override
  void dispose() {
    _cancelEventsListen?.call();
    _room.disconnect().catchError((_) {});
    _room.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    try {
      final creds = await _repository.getJoinToken(widget.callId);
      if (creds.serverUrl.isEmpty || creds.token.isEmpty) {
        throw StateError('Missing LiveKit credentials.');
      }
      await _room.connect(
        creds.serverUrl,
        creds.token,
        connectOptions: const ConnectOptions(autoSubscribe: true),
      );

      // Audio-only: enable mic, never camera.
      final local = _room.localParticipant;
      await local?.setMicrophoneEnabled(true);
      try {
        await local?.setCameraEnabled(false);
      } catch (_) {
        // Camera may be unavailable — audio-only is all we need.
      }
      // Route to speaker by default for hands-free fellowship calls.
      try {
        await _room.setSpeakerOn(_speakerOn);
      } catch (_) {}

      // Peer may already be in the room before we subscribed.
      final hasRemote = _room.remoteParticipants.isNotEmpty;

      if (mounted) {
        setState(() {
          _connecting = false;
          _remoteConnected = hasRemote;
        });
      }
    } catch (err) {
      if (mounted) {
        setState(() {
          _connecting = false;
          _error =
              'Could not connect the call. Check mic permission and LiveKit setup, then try again.';
        });
      }
    }
  }

  void _handleEvent(RoomEvent event) {
    if (!mounted) return;
    if (event is ParticipantConnectedEvent) {
      setState(() => _remoteConnected = true);
    } else if (event is ParticipantDisconnectedEvent) {
      // The other party left — wrap up politely.
      _hangUp();
    } else if (event is TrackSubscribedEvent) {
      if (event.track.kind == TrackType.AUDIO) {
        event.track.enable(); // route incoming audio
      }
    } else if (event is RoomDisconnectedEvent) {
      if (mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _toggleMute() async {
    final nextMuted = !_micMuted;
    // setMicrophoneEnabled takes "enabled", which is the inverse of muted.
    await _room.localParticipant?.setMicrophoneEnabled(!nextMuted);
    if (mounted) setState(() => _micMuted = nextMuted);
  }

  Future<void> _toggleSpeaker() async {
    final next = !_speakerOn;
    try {
      await _room.setSpeakerOn(next);
    } catch (_) {
      // Desktop/web may not support speaker routing — keep UI in sync anyway.
    }
    if (mounted) setState(() => _speakerOn = next);
  }

  Future<void> _hangUp() async {
    try {
      await _room.disconnect();
      await _repository.end(widget.callId);
    } catch (_) {
      // Best-effort cleanup.
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B0817) : const Color(0xFF14101F),
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),
            CircleAvatar(
              radius: 56,
              backgroundColor: Colors.white.withValues(alpha: 0.08),
              child: Icon(
                Icons.person_rounded,
                size: 52,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _connecting
                  ? 'Connecting…'
                  : _remoteConnected
                      ? 'Connected'
                      : 'Waiting for the other person…',
              style: GoogleFonts.manrope(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Voice call · ElitesCircle',
              style: GoogleFonts.manrope(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 13,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.manrope(color: Colors.redAccent, fontSize: 13),
                ),
              ),
            ],
            const Spacer(flex: 3),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _CallControlButton(
                  icon: _micMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                  label: _micMuted ? 'Unmute' : 'Mute',
                  onPressed: _connecting ? null : _toggleMute,
                ),
                const SizedBox(width: 20),
                _CallControlButton(
                  icon: Icons.call_end_rounded,
                  label: 'End',
                  isDanger: true,
                  onPressed: _hangUp,
                ),
                const SizedBox(width: 20),
                _CallControlButton(
                  icon: _speakerOn
                      ? Icons.volume_up_rounded
                      : Icons.volume_off_rounded,
                  label: 'Speaker',
                  onPressed: _connecting ? null : _toggleSpeaker,
                ),
              ],
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}

class _CallControlButton extends StatelessWidget {
  const _CallControlButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isDanger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final color = isDanger ? const Color(0xFFEF4444) : Colors.white;
    return Column(
      children: [
        SizedBox(
          width: 60,
          height: 60,
          child: FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor:
                  isDanger ? const Color(0xFFEF4444) : Colors.white.withValues(alpha: 0.12),
              shape: const CircleBorder(),
              padding: EdgeInsets.zero,
            ),
            child: Icon(icon, color: color, size: 26),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.manrope(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
