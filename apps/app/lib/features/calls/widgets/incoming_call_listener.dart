import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:elites_circle_app/features/calls/repositories/calls_repository.dart';

final callsRepositoryProvider = Provider<CallsRepository>((ref) => CallsRepository());

/// App-wide service that listens for incoming audio calls over Supabase
/// Realtime and surfaces a native-style ring dialog.
class IncomingCallListener extends ConsumerStatefulWidget {
  const IncomingCallListener({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<IncomingCallListener> createState() =>
      _IncomingCallListenerState();
}

class _IncomingCallListenerState extends ConsumerState<IncomingCallListener> {
  RealtimeChannel? _channel;
  bool _ringDialogOpen = false;

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() {
    final repo = ref.read(callsRepositoryProvider);
    try {
      _channel = repo.listenForIncomingCalls((call) {
        if (!mounted || _ringDialogOpen) return;
        _showRingDialog(repo, call);
      });
    } catch (_) {
      // Signed out or realtime unavailable — calls simply won't ring.
    }
  }

  void _showRingDialog(CallsRepository repo, CallInfo call) {
    setState(() => _ringDialogOpen = true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _IncomingRingDialog(
          call: call,
          onAccept: () async {
            Navigator.of(dialogContext).pop();
            _ringDialogOpen = false;
            try {
              await repo.accept(call.id);
              if (mounted) context.push('/calls/${call.id}');
            } catch (_) {
              // The call may already have been missed/ended.
            }
          },
          onDecline: () async {
            Navigator.of(dialogContext).pop();
            _ringDialogOpen = false;
            try {
              await repo.decline(call.id);
            } catch (_) {}
          },
        );
      },
    ).then((_) => _ringDialogOpen = false);
  }

  @override
  void dispose() {
    final channel = _channel;
    if (channel != null) {
      ref.read(callsRepositoryProvider).unsubscribe(channel);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _IncomingRingDialog extends StatelessWidget {
  const _IncomingRingDialog({
    required this.call,
    required this.onAccept,
    required this.onDecline,
  });

  final CallInfo call;
  final Future<void> Function() onAccept;
  final Future<void> Function() onDecline;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1B1530),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircleAvatar(
            radius: 36,
            backgroundColor: Colors.white12,
            child: Icon(Icons.person_rounded, size: 40, color: Colors.white70),
          ),
          const SizedBox(height: 16),
          Text(
            'Incoming Voice Call',
            style: GoogleFonts.fraunces(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton(
                onPressed: onDecline,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(18),
                ),
                child: const Icon(Icons.call_end_rounded, color: Colors.white),
              ),
              const SizedBox(width: 24),
              FilledButton(
                onPressed: onAccept,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF34D399),
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(18),
                ),
                child: const Icon(Icons.call_rounded, color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
