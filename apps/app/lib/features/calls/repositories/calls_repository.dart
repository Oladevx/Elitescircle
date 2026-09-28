import 'dart:async';

import 'package:dio/dio.dart';
import 'package:elites_circle_app/core/config/app_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:elites_circle_app/core/network/dio_client.dart';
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
      direction:
          currentUserId != null && callerId == currentUserId ? 'outgoing' : 'incoming',
    );
  }
}

/// Data source for 1-on-1 audio calls.
///
/// Signaling rides on Supabase Realtime (the `calls` table), so ring /
/// accept / decline / end events reach the other party without a
/// websocket gateway; the REST API issues LiveKit tokens.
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

  /// Start a call. Returns the created ringing call.
  Future<CallInfo> startCall(String calleeId) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/calls',
      options: _authOpts(),
      data: {'calleeId': calleeId},
    );
    return CallInfo.fromJson(res.data!, currentUserId: _currentUserId);
  }

  Future<void> accept(String callId) =>
      _dio.post('/calls/$callId/accept', options: _authOpts());

  Future<void> decline(String callId) =>
      _dio.post('/calls/$callId/decline', options: _authOpts());

  Future<void> end(String callId) =>
      _dio.post('/calls/$callId/end', options: _authOpts());

  /// LiveKit join credentials for an accepted (or still ringing) call.
  Future<({String token, String serverUrl, String roomName})> getJoinToken(
      String callId) async {
    final res = await _dio.get<Map<String, dynamic>>('/calls/$callId/token',
        options: _authOpts());
    final data = res.data!;
    return (
      token: data['token'] as String,
      serverUrl: data['serverUrl'] as String,
      roomName: data['roomName'] as String,
    );
  }

  Future<List<CallInfo>> fetchHistory({int limit = 50}) async {
    final res = await _dio.get<List<dynamic>>(
      '/calls',
      options: _authOpts(),
      queryParameters: {'limit': limit},
    );
    return (res.data ?? []).map((e) {
      final map = e as Map<String, dynamic>;
      map['created_at'] ??= map['createdAt'];
      return CallInfo.fromJson(map, currentUserId: _currentUserId);
    }).toList();
  }

  /// Listen for incoming ringing calls addressed to the current user.
  /// Returns a subscription — cancel it when the listener screen closes.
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
        if (newRow != null && newRow['status'] == 'ringing') {
          onRing(CallInfo.fromJson(newRow, currentUserId: userId));
        }
      },
    );
    channel.subscribe();
    return channel;
  }

  /// Listen for any status change on a specific call (accept/decline/end).
  RealtimeChannel listenForCallUpdates(
    String callId,
    void Function(CallStatus status) onChanged,
  ) {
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
        final newRow = payload.newRecord;
        if (newRow != null) {
          onChanged(CallInfo._statusFrom(newRow['status'] as String?));
        }
      },
    );
    channel.subscribe();
    return channel;
  }

  Future<void> unsubscribe(RealtimeChannel channel) =>
      _client.removeChannel(channel);
}
