enum UserRole {
  student,
  mentor,
  admin,
}

extension UserRoleExtension on UserRole {
  String toDbString() {
    return name;
  }

  static UserRole fromDbString(String str) {
    switch (str.toLowerCase()) {
      case 'mentor':
        return UserRole.mentor;
      case 'admin':
        return UserRole.admin;
      case 'student':
      default:
        return UserRole.student;
    }
  }

  String get displayName {
    switch (this) {
      case UserRole.student:
        return 'Student / Disciple';
      case UserRole.mentor:
        return 'Kingdom Mentor';
      case UserRole.admin:
        return 'Administrator';
    }
  }
}

enum MentorTitle {
  pastor,
  apostle,
  prophet,
  evangelist,
  teacher,
  ministry_leader,
  entrepreneur,
  coach,
  author,
  worship_leader,
}

extension MentorTitleExtension on MentorTitle {
  String toDbString() => name;

  static MentorTitle fromDbString(String str) {
    return MentorTitle.values.firstWhere(
      (e) => e.name == str,
      orElse: () => MentorTitle.ministry_leader,
    );
  }

  String get displayName {
    switch (this) {
      case MentorTitle.pastor:
        return 'Pastor';
      case MentorTitle.apostle:
        return 'Apostle';
      case MentorTitle.prophet:
        return 'Prophet';
      case MentorTitle.evangelist:
        return 'Evangelist';
      case MentorTitle.teacher:
        return 'Teacher / Scholar';
      case MentorTitle.ministry_leader:
        return 'Ministry Leader';
      case MentorTitle.entrepreneur:
        return 'Kingdom Entrepreneur';
      case MentorTitle.coach:
        return 'Life / Executive Coach';
      case MentorTitle.author:
        return 'Christian Author';
      case MentorTitle.worship_leader:
        return 'Worship Leader';
    }
  }
}

enum VerificationStatus {
  unverified,
  pending,
  verified,
  rejected,
}

extension VerificationStatusExtension on VerificationStatus {
  String toDbString() => name;

  static VerificationStatus fromDbString(String str) {
    return VerificationStatus.values.firstWhere(
      (e) => e.name == str,
      orElse: () => VerificationStatus.unverified,
    );
  }

  String get displayName {
    switch (this) {
      case VerificationStatus.unverified:
        return 'Unverified';
      case VerificationStatus.pending:
        return 'Pending Review';
      case VerificationStatus.verified:
        return 'Verified Kingdom Mentor';
      case VerificationStatus.rejected:
        return 'Application Rejected';
    }
  }
}
