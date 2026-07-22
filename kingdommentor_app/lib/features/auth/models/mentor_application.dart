import 'package:kingdommentor_app/core/constants/enums.dart';

class MentorApplication {
  final String id;
  final String mentorId;
  final String idDocumentUrl;
  final String? recommendationLetterUrl;
  final String ministryWebsiteOrSocial;
  final bool statementOfFaithAccepted;
  final VerificationStatus status;
  final String? adminNotes;
  final DateTime submittedAt;
  final DateTime? reviewedAt;

  MentorApplication({
    required this.id,
    required this.mentorId,
    required this.idDocumentUrl,
    this.recommendationLetterUrl,
    required this.ministryWebsiteOrSocial,
    required this.statementOfFaithAccepted,
    required this.status,
    this.adminNotes,
    required this.submittedAt,
    this.reviewedAt,
  });

  factory MentorApplication.fromJson(Map<String, dynamic> json) {
    return MentorApplication(
      id: json['id'] as String,
      mentorId: json['mentor_id'] as String,
      idDocumentUrl: json['id_document_url'] as String? ?? '',
      recommendationLetterUrl: json['recommendation_letter_url'] as String?,
      ministryWebsiteOrSocial: json['ministry_website_or_social'] as String? ?? '',
      statementOfFaithAccepted: json['statement_of_faith_accepted'] as bool? ?? false,
      status: VerificationStatusExtension.fromDbString(json['status'] as String? ?? 'pending'),
      adminNotes: json['admin_notes'] as String?,
      submittedAt: DateTime.parse(json['submitted_at'] as String? ?? DateTime.now().toIso8601String()),
      reviewedAt: json['reviewed_at'] != null ? DateTime.parse(json['reviewed_at'] as String) : null,
    );
  }
}
