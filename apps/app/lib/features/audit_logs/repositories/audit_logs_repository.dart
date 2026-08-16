import 'package:elites_circle_app/features/audit_logs/models/audit_log_entry.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuditLogsRepository {
  AuditLogsRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<AuditLogEntry>> fetchAuditLogs({String? filterAction}) async {
    var query = _client.from('audit_logs').select('*');
    if (filterAction != null && filterAction.isNotEmpty && filterAction != 'ALL') {
      query = query.ilike('action', '%$filterAction%');
    }

    final response = await query.order('created_at', ascending: false);
    return (response as List).map((json) => AuditLogEntry.fromJson(json as Map<String, dynamic>)).toList();
  }
}
