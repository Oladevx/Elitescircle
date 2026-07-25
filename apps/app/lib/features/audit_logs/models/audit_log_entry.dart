class AuditLogEntry {
  final String id;
  final String actorId;
  final String actorRole;
  final String action;
  final String targetType;
  final String targetId;
  final Map<String, dynamic> metadata;
  final String ipAddress;
  final DateTime createdAt;

  AuditLogEntry({
    required this.id,
    required this.actorId,
    required this.actorRole,
    required this.action,
    required this.targetType,
    required this.targetId,
    required this.metadata,
    required this.ipAddress,
    required this.createdAt,
  });

  factory AuditLogEntry.fromJson(Map<String, dynamic> json) {
    return AuditLogEntry(
      id: json['id'] as String,
      actorId: json['actor_id'] ?? json['actorId'] ?? '',
      actorRole: json['actor_role'] ?? json['actorRole'] ?? 'user',
      action: json['action'] as String? ?? 'SENSITIVE_ACTION',
      targetType: json['target_type'] ?? json['targetType'] ?? 'system',
      targetId: json['target_id'] ?? json['targetId'] ?? '',
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
      ipAddress: json['ip_address'] ?? json['ipAddress'] ?? '127.0.0.1',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
    );
  }
}
