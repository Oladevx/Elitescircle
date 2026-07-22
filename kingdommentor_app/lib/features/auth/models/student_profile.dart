class StudentProfile {
  final String id;
  final String? bio;
  final List<String> interests;
  final String? spiritualGoals;
  final String? country;
  final DateTime createdAt;
  final DateTime updatedAt;

  StudentProfile({
    required this.id,
    this.bio,
    required this.interests,
    this.spiritualGoals,
    this.country,
    required this.createdAt,
    required this.updatedAt,
  });

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      id: json['id'] as String,
      bio: json['bio'] as String?,
      interests: (json['interests'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      spiritualGoals: json['spiritual_goals'] as String?,
      country: json['country'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String? ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] as String? ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bio': bio,
      'interests': interests,
      'spiritual_goals': spiritualGoals,
      'country': country,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
