import 'package:kingdommentor_app/core/constants/enums.dart';

class Testimony {
  final String title;
  final String text;
  final int? year;

  Testimony({required this.title, required this.text, this.year});

  factory Testimony.fromJson(Map<String, dynamic> json) {
    return Testimony(
      title: json['title'] as String? ?? '',
      text: json['text'] as String? ?? '',
      year: json['year'] as int?,
    );
  }

  Map<String, dynamic> toJson() => {'title': title, 'text': text, 'year': year};
}

class MentorProfile {
  final String id;
  final String ministryName;
  final MentorTitle primaryTitle;
  final List<MentorTitle> secondaryTitles;
  final String biography;
  final int yearsInMinistry;
  final List<Testimony> testimonies;
  final Map<String, dynamic> socialLinks;
  final VerificationStatus verificationStatus;
  final String? verificationRejectionReason;
  final DateTime? verifiedAt;
  final String? verifiedBy;
  final double aggregateRating;
  final int totalReviews;
  final int totalStudents;
  final DateTime createdAt;
  final DateTime updatedAt;

  MentorProfile({
    required this.id,
    required this.ministryName,
    required this.primaryTitle,
    required this.secondaryTitles,
    required this.biography,
    required this.yearsInMinistry,
    required this.testimonies,
    required this.socialLinks,
    required this.verificationStatus,
    this.verificationRejectionReason,
    this.verifiedAt,
    this.verifiedBy,
    required this.aggregateRating,
    required this.totalReviews,
    required this.totalStudents,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MentorProfile.fromJson(Map<String, dynamic> json) {
    final rawSecTitles = (json['secondary_titles'] as List<dynamic>?) ?? [];
    final secTitles = rawSecTitles.map((t) => MentorTitleExtension.fromDbString(t.toString())).toList();

    final rawTestimonies = (json['testimonies'] as List<dynamic>?) ?? [];
    final testimoniesList = rawTestimonies.map((t) => Testimony.fromJson(t as Map<String, dynamic>)).toList();

    return MentorProfile(
      id: json['id'] as String,
      ministryName: json['ministry_name'] as String? ?? '',
      primaryTitle: MentorTitleExtension.fromDbString(json['primary_title'] as String? ?? 'ministry_leader'),
      secondaryTitles: secTitles,
      biography: json['biography'] as String? ?? '',
      yearsInMinistry: (json['years_in_ministry'] as num?)?.toInt() ?? 0,
      testimonies: testimoniesList,
      socialLinks: (json['social_links'] as Map<String, dynamic>?) ?? {},
      verificationStatus: VerificationStatusExtension.fromDbString(json['verification_status'] as String? ?? 'unverified'),
      verificationRejectionReason: json['verification_rejection_reason'] as String?,
      verifiedAt: json['verified_at'] != null ? DateTime.parse(json['verified_at'] as String) : null,
      verifiedBy: json['verified_by'] as String?,
      aggregateRating: (json['aggregate_rating'] as num?)?.toDouble() ?? 0.0,
      totalReviews: (json['total_reviews'] as num?)?.toInt() ?? 0,
      totalStudents: (json['total_students'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String? ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] as String? ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ministry_name': ministryName,
      'primary_title': primaryTitle.toDbString(),
      'secondary_titles': secondaryTitles.map((t) => t.toDbString()).toList(),
      'biography': biography,
      'years_in_ministry': yearsInMinistry,
      'testimonies': testimonies.map((t) => t.toJson()).toList(),
      'social_links': socialLinks,
      'verification_status': verificationStatus.toDbString(),
      'verification_rejection_reason': verificationRejectionReason,
      'verified_at': verifiedAt?.toIso8601String(),
      'verified_by': verifiedBy,
      'aggregate_rating': aggregateRating,
      'total_reviews': totalReviews,
      'total_students': totalStudents,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  bool get isVerified => verificationStatus == VerificationStatus.verified;
}
