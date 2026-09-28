import 'package:elites_circle_app/core/utils/safe_parse.dart';
class CommunityReport {
  final String id;
  final String targetType; // 'discussion' or 'comment'
  final String targetId;
  final String reporterId;
  final String reporterName;
  final String reason;
  final String status; // 'pending', 'resolved', 'dismissed'
  final String? targetSnippet;
  final DateTime createdAt;
  final DateTime? resolvedAt;
  final String? resolutionNotes;

  CommunityReport({
    required this.id,
    required this.targetType,
    required this.targetId,
    required this.reporterId,
    required this.reporterName,
    required this.reason,
    required this.status,
    this.targetSnippet,
    required this.createdAt,
    this.resolvedAt,
    this.resolutionNotes,
  });

  factory CommunityReport.fromJson(Map<String, dynamic> json) {
    return CommunityReport(
      id: json['id'] as String,
      targetType: (json['target_type'] ?? json['targetType'] ?? 'discussion') as String,
      targetId: (json['target_id'] ?? json['targetId'] ?? '') as String,
      reporterId: (json['reporter_id'] ?? json['reporterId'] ?? '') as String,
      reporterName: (json['reporter_name'] ?? json['reporterName'] ?? 'Community Member') as String,
      reason: json['reason'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      targetSnippet: (json['target_snippet'] ?? json['targetSnippet']) as String?,
      createdAt: json['created_at'] != null
          ? safeParseDateTime(json['created_at'])
          : DateTime.now(),
      resolvedAt: json['resolved_at'] != null
          ? safeParseDateTime(json['resolved_at'])
          : null,
      resolutionNotes: (json['resolution_notes'] ?? json['resolutionNotes']) as String?,
    );
  }
}
