import 'package:elites_circle_app/features/audit_logs/models/audit_log_entry.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuditLogsRepository {
  AuditLogsRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<AuditLogEntry>> fetchAuditLogs({String? filterAction}) async {
    try {
      var query = _client.from('audit_logs').select('*');
      if (filterAction != null && filterAction.isNotEmpty && filterAction != 'ALL') {
        query = query.ilike('action', '%$filterAction%');
      }

      final response = await query.order('created_at', ascending: false);
      return (response as List).map((json) => AuditLogEntry.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      return _getDemoLogs(filterAction);
    }
  }

  List<AuditLogEntry> _getDemoLogs(String? filterAction) {
    final logs = [
      AuditLogEntry(
        id: 'audit-101',
        actorId: 'admin-1',
        actorRole: 'admin',
        action: 'APPROVE_MENTOR_KYC',
        targetType: 'mentor_verification_documents',
        targetId: 'doc-7788',
        metadata: {'mentorId': 'mentor-1', 'reviewerId': 'admin-1', 'notes': 'Government ID & credentials verified.'},
        ipAddress: '192.168.1.100',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      AuditLogEntry(
        id: 'audit-102',
        actorId: 'admin-1',
        actorRole: 'admin',
        action: 'INITIATE_MENTOR_PAYOUT',
        targetType: 'payouts',
        targetId: 'pay-501',
        metadata: {'mentorId': 'mentor-1', 'amountCents': 450000, 'payoutMethod': 'stripe_connect'},
        ipAddress: '192.168.1.100',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      AuditLogEntry(
        id: 'audit-103',
        actorId: 'admin-1',
        actorRole: 'admin',
        action: 'PROCESS_REFUND_TRANSACTION',
        targetType: 'payments',
        targetId: 'pay-202',
        metadata: {'buyerId': 'stud-1', 'refundAmountCents': 9900, 'reason': 'Program cancellation within 24h refund window'},
        ipAddress: '192.168.1.100',
        createdAt: DateTime.now().subtract(const Duration(hours: 18)),
      ),
      AuditLogEntry(
        id: 'audit-104',
        actorId: 'mentor-1',
        actorRole: 'mentor',
        action: 'DELETE_COMMUNITY_POST',
        targetType: 'discussions',
        targetId: 'disc-404',
        metadata: {'programId': 'prog-1', 'deletionReason': 'Off-topic spam in community feed'},
        ipAddress: '192.168.1.105',
        createdAt: DateTime.now().subtract(const Duration(hours: 6)),
      ),
      AuditLogEntry(
        id: 'audit-105',
        actorId: 'admin-1',
        actorRole: 'admin',
        action: 'DEANONYMIZE_PRAYER_REQUEST_ADMIN_ESCALATION',
        targetType: 'prayer_requests',
        targetId: 'pray-999',
        metadata: {'requestId': 'pray-999', 'investigationReason': 'Safety threat investigation per Loop 27 policy'},
        ipAddress: '192.168.1.100',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    ];

    if (filterAction != null && filterAction.isNotEmpty && filterAction != 'ALL') {
      return logs.where((l) => l.action.toLowerCase().contains(filterAction.toLowerCase())).toList();
    }

    return logs;
  }
}
