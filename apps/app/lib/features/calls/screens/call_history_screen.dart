import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import 'package:elites_circle_app/features/calls/repositories/calls_repository.dart';

/// Voice call history with redial. Reachable at /student/calls.
class CallHistoryScreen extends StatefulWidget {
  const CallHistoryScreen({super.key});

  @override
  State<CallHistoryScreen> createState() => _CallHistoryScreenState();
}

class _CallHistoryScreenState extends State<CallHistoryScreen> {
  final CallsRepository _repository = CallsRepository();
  List<CallInfo>? _calls;
  String? _error;
  bool _dialing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final calls = await _repository.fetchHistory();
      if (mounted) setState(() => _calls = calls);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not load call history.');
      }
    }
  }

  /// Redial the other participant of a past call.
  Future<void> _startCall(CallInfo call) async {
    if (_dialing) return;
    setState(() => _dialing = true);
    try {
      final otherId = call.isIncoming ? call.callerId : call.calleeId;
      final newCall = await _repository.startCall(otherId);
      if (mounted) context.push('/calls/${newCall.id}');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not start the call. Try again shortly.')),
        );
      }
    } finally {
      if (mounted) setState(() => _dialing = false);
    }
  }

  String _statusLabel(CallInfo call) {
    switch (call.status) {
      case CallStatus.accepted:
        return 'Connected';
      case CallStatus.declined:
        return 'Declined';
      case CallStatus.missed:
        return 'Missed';
      case CallStatus.ended:
        return 'Ended';
      case CallStatus.ringing:
        return 'Ringing';
    }
  }

  Color _statusColor(CallInfo call) {
    switch (call.status) {
      case CallStatus.accepted:
        return const Color(0xFF10B981);
      case CallStatus.missed:
      case CallStatus.declined:
        return const Color(0xFFEF4444);
      default:
        return Colors.amber;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Voice Calls')),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_error != null) {
      return Center(child: Text(_error!));
    }
    if (_calls == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_calls!.isEmpty) {
      return const Center(
        child: Text('No calls yet. Voice calls appear here.'),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        itemCount: _calls!.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final call = _calls![index];
          final createdAt = DateTime.tryParse(call.createdAt)?.toLocal();
          return ListTile(
            leading: Icon(
              call.isIncoming
                  ? Icons.call_received_rounded
                  : Icons.call_made_rounded,
              color: _statusColor(call),
            ),
            title: Text(
              call.isIncoming ? 'Incoming voice call' : 'Outgoing voice call',
              style: GoogleFonts.manrope(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            subtitle: Text(
              createdAt != null
                  ? DateFormat('MMM d, yyyy · HH:mm').format(createdAt)
                  : '',
              style: GoogleFonts.manrope(fontSize: 12),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _statusLabel(call),
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    color: _statusColor(call),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  icon: _dialing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.call_rounded),
                  tooltip: 'Call again',
                  onPressed: _dialing ? null : () => _startCall(call),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
