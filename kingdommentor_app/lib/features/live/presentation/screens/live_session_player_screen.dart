import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/live/providers/live_provider.dart';
import 'package:go_router/go_router.dart';

class LiveSessionPlayerScreen extends ConsumerStatefulWidget {
  final String sessionId;

  const LiveSessionPlayerScreen({super.key, required this.sessionId});

  @override
  ConsumerState<LiveSessionPlayerScreen> createState() => _LiveSessionPlayerScreenState();
}

class _LiveSessionPlayerScreenState extends ConsumerState<LiveSessionPlayerScreen> {
  final _fallbackUrlController = TextEditingController();
  bool _isUpdating = false;

  @override
  void dispose() {
    _fallbackUrlController.dispose();
    super.dispose();
  }

  Future<void> _setFallbackUrl() async {
    if (_fallbackUrlController.text.trim().isEmpty) return;
    setState(() => _isUpdating = true);

    try {
      final repo = ref.read(liveRepositoryProvider);
      await repo.setFallbackUrl(widget.sessionId, _fallbackUrlController.text.trim());
      ref.refresh(liveSessionAccessProvider(widget.sessionId));
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Backup link updated for all attendees!'), backgroundColor: AppTheme.warningAmber),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accessAsync = ref.watch(liveSessionAccessProvider(widget.sessionId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kingdom Live Masterclass'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {},
          ),
        ],
      ),
      body: accessAsync.when(
        data: (data) {
          final isAuthorized = data['authorized'] as bool? ?? false;
          if (!isAuthorized) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.gpp_bad, size: 72, color: AppTheme.errorRed),
                    const SizedBox(height: 16),
                    Text('Access Restricted', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.errorRed)),
                    const SizedBox(height: 8),
                    Text(data['error'] ?? 'You are not enrolled in this live cohort session.'),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => context.go('/discovery'),
                      child: const Text('Return to Discovery Catalog'),
                    ),
                  ],
                ),
              ),
            );
          }

          final roomName = data['room_name'] as String;
          final jitsiDomain = data['jitsi_domain'] as String? ?? 'meet.jit.si';
          final isHost = data['is_host'] as bool? ?? false;
          final fallbackUrl = data['fallback_meeting_url'] as String?;
          final status = data['status'] as String? ?? 'scheduled';

          return Column(
            children: [
              // Fallback Alert Banner
              if (fallbackUrl != null && fallbackUrl.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  color: AppTheme.warningAmber,
                  child: Row(
                    children: [
                      const Icon(Icons.warning, color: Colors.black),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Primary Jitsi stream has a backup link active.',
                          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white),
                        onPressed: () {
                          // Opens fallback Zoom / Meet link
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Opening Backup URL: $fallbackUrl')));
                        },
                        child: const Text('Open Zoom/Meet Backup'),
                      ),
                    ],
                  ),
                ),
              ],

              // Main Video Container
              Expanded(
                child: Container(
                  color: Colors.black,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.video_call, size: 80, color: AppTheme.primaryGold),
                        const SizedBox(height: 16),
                        Text(
                          'Jitsi Meet Live Video Room',
                          style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 8),
                        Text('Room: $roomName @ $jitsiDomain', style: const TextStyle(color: AppTheme.textMuted)),
                        const SizedBox(height: 16),
                        Chip(
                          backgroundColor: status == 'live' ? AppTheme.errorRed : AppTheme.surfaceNavy,
                          label: Text(
                            status == 'live' ? '● LIVE STREAMING' : 'WAITING FOR MENTOR',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Host Control Bar
              if (isHost) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  color: AppTheme.surfaceNavy,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(foregroundColor: AppTheme.warningAmber),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              backgroundColor: AppTheme.cardNavy,
                              title: const Text('Set Backup Zoom / Meet URL'),
                              content: TextField(
                                controller: _fallbackUrlController,
                                decoration: const InputDecoration(hintText: 'https://zoom.us/j/...'),
                              ),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                                ElevatedButton(onPressed: _setFallbackUrl, child: const Text('Set Backup')),
                              ],
                            ),
                          );
                        },
                        icon: const Icon(Icons.link),
                        label: const Text('Backup Link'),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successGreen),
                        onPressed: () async {
                          final repo = ref.read(liveRepositoryProvider);
                          await repo.startLiveSession(widget.sessionId);
                          ref.refresh(liveSessionAccessProvider(widget.sessionId));
                        },
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Start Class'),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
                        onPressed: () async {
                          final repo = ref.read(liveRepositoryProvider);
                          await repo.endLiveSession(widget.sessionId);
                          ref.refresh(liveSessionAccessProvider(widget.sessionId));
                        },
                        icon: const Icon(Icons.stop),
                        label: const Text('End Meeting for All'),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
