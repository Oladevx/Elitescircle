import 'package:kingdommentor_app/core/constants/enums.dart';

class UserProfile {
  final String id;
  final String email;
  final String fullName;
  final String? avatarUrl;
  final String? phoneNumber;
  final List<UserRole> roles;
  final UserRole activeRole;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserProfile({
    required this.id,
    required this.email,
    required this.fullName,
    this.avatarUrl,
    this.phoneNumber,
    required this.roles,
    required this.activeRole,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawRoles = (json['roles'] as List<dynamic>?) ?? ['student'];
    final rolesList = rawRoles.map((r) => UserRoleExtension.fromDbString(r.toString())).toList();

    return UserProfile(
      id: json['id'] as String,
      email: json['email'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
      phoneNumber: json['phone_number'] as String?,
      roles: rolesList,
      activeRole: UserRoleExtension.fromDbString(json['active_role'] as String? ?? 'student'),
      createdAt: DateTime.parse(json['created_at'] as String? ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] as String? ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'avatar_url': avatarUrl,
      'phone_number': phoneNumber,
      'roles': roles.map((r) => r.toDbString()).toList(),
      'active_role': activeRole.toDbString(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  bool get isMentor => roles.contains(UserRole.mentor);
  bool get isAdmin => roles.contains(UserRole.admin);
}
