import 'dart:async';

import 'package:dio/dio.dart';
import 'package:elites_circle_app/core/config/app_config.dart';
import 'package:elites_circle_app/core/network/dio_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// 1-on-1 audio call state, mirrored from the `calls` DB table.
enum CallStatus { ringing, accepted, declined, ended, missed }

class CallInfo {
  const CallInfo({
    required this.id,
    required this.roomName,
    required this.callerId,
    required this.calleeId,
    required this.status,
    required this.createdAt,
    this.direction = 'incoming',
  });

  final String id;
  final String roomName;
  final String callerId;
  final String calleeId;
  final CallStatus status;
  final String createdAt;
  final String direction;

  bool get isIncoming => direction == 'incoming';

  static CallStatus _statusFrom(String? raw) {
    switch (raw) {
      case 'accepted':
        return CallStatus.accepted;
      case 'declined':
        return CallStatus.declined;
      case 'ended':
        return CallStatus.ended;
      case 'missed':
        return CallStatus.missed;
      default:
        return CallStatus.ringing;
    }
  }

  factory CallInfo.fromJson(Map<String, dynamic> json, {String? currentUserId}) {
    final callerId = json['caller_id'] as String;
    return CallInfo(
      id: json['id'] as String,
      createdAt: (json['created_at'] ?? '') as String,
      roomName: json['room_name'] as String,
      callerId: callerId,
      calleeId: json['callee_id'] as String,
      status: _statusFrom(json['status'] as String?),
      direction: currentUserId != null && callerId == currentUserId
          ? 'outgoing'
          : 'incoming',
    );
  }
}

/// Data source for 1-on-1 audio calls.
/// Uses Supabase `calls` table directly (enforced by RLS policies in 00061_calls_schema.sql)
/// with REST API fallback for LiveKit tokens.
class CallsRepository {
  CallsRepository({SupabaseClient? client, Dio? dio})
      : _client = client ?? Supabase.instance.client,
        _dio = dio ?? createDio();

  final SupabaseClient _client;
  final Dio _dio;

  String? get _currentUserId => _client.auth.currentUser?.id;

  Options _authOpts() {
    final token = _client.auth.currentSession?.accessToken;
    final headers = <String, dynamic>{};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return Options(headers: headers);
  }

  /// Start a call directly via Supabase `calls` table.
  Future<CallInfo> startCall(String calleeId) async {
    final callerId = _currentUserId;
    if (callerId == null) {
      throw StateError('Please sign in to place an audio call.');
    }
    final roomName =
        'ec-call-${callerId.substring(0, 6)}-${DateTime.now().millisecondsSinceEpoch}';
    final row = await _client
        .from('calls')
        .insert({
          'room_name': roomName,
          'caller_id': callerId,
          'callee_id': calleeId,
          'status': 'ringing',
          'started_at': DateTime.now().toIso8601String(),
        })
        .select()
        .single();
    return CallInfo.fromJson(row, currentUserId: callerId);
  }

  Future<void> accept(String callId) async {
    await _client.from('calls').update({
      'status': 'accepted',
      'answered_at': DateTime.now().toIso8601String(),
    }).eq('id', callId);
  }

  Future<void> decline(String callId) async {
    await _client.from('calls').update({
      'status': 'declined',
      'ended_at': DateTime.now().toIso8601String(),
    }).eq('id', callId);
  }

  Future<void> end(String callId) async {
    await _client.from('calls').update({
      'status': 'ended',
      'ended_at': DateTime.now().toIso8601String(),
    }).eq('id', callId);
  }

  /// Join credentials for an accepted (or ringing) call.
  Future<({String token, String serverUrl, String roomName})> getJoinToken(
    String callId,
  ) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/calls/$callId/token',
        options: _authOpts(),
      );
      final data = res.data!;
      return (
        token: data['token'] as String,
        serverUrl: data['serverUrl'] as String,
        roomName: data['roomName'] as String,
      );
    } catch (_) {
      final row = await _client
          .from('calls')
          .select('room_name')
          .eq('id', callId)
          .single();
      return (
        token: '',
        serverUrl: AppConfig.jitsiServerUrl,
        roomName: (row['room_name'] as String?) ?? 'elitescircle-audio-$callId',
      );
    }
  }

  Future<List<CallInfo>> fetchHistory({int limit = 50}) async {
    final userId = _currentUserId;
    if (userId == null) return [];
    final rows = await _client
        .from('calls')
        .select('*')
        .or('caller_id.eq.$userId,callee_id.eq.$userId')
        .order('created_at', ascending: false)
        .limit(limit);
    return (rows as List).map((e) {
      final map = Map<String, dynamic>.from(e as Map);
      return CallInfo.fromJson(map, currentUserId: userId);
    }).toList();
  }

  /// Listen for incoming ringing calls addressed to the current user.
  RealtimeChannel listenForIncomingCalls(void Function(CallInfo call) onRing) {
    final userId = _currentUserId;
    if (userId == null) {
      throw StateError('Cannot listen for calls while signed out.');
    }

    final channel = _client.channel('incoming-calls');
    channel.onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'calls',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'callee_id',
        value: userId,
      ),
      callback: (payload) {
        final newRow = payload.newRecord;
        if (newRow.isEmpty) return;
        final info = CallInfo.fromJson(newRow, currentUserId: userId);
        if (info.status == CallStatus.ringing) {
          onRing(info);
        }
      },
    );
    channel.subscribe();
    return channel;
  }

  /// Listen for state changes on a single call.
  RealtimeChannel watchCall(
    String callId,
    void Function(CallInfo updated) onChange,
  ) {
    final userId = _currentUserId;
    final channel = _client.channel('call-$callId');
    channel.onPostgresChanges(
      event: PostgresChangeEvent.update,
      schema: 'public',
      table: 'calls',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'id',
        value: callId,
      ),
      callback: (payload) {
        final row = payload.newRecord;
        if (row.isEmpty) return;
        onChange(CallInfo.fromJson(row, currentUserId: userId));
      },
    );
    channel.subscribe();
    return channel;
  }

  Future<void> unsubscribe(RealtimeChannel? channel) async {
    if (channel != null) {
      await _client.removeChannel(channel);
    }
  }
}
