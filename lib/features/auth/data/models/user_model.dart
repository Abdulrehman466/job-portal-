import '../../domain/entities/user_entity.dart';
import '../../../../core/constants/app_constants.dart';

/// Data-layer model: knows how to (de)serialize to/from Firestore JSON.
/// Extends [UserEntity] so it can be used anywhere an entity is expected.
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    super.photoUrl,
    required super.role,
    super.resumeUrl,
    super.headline,
    super.skills,
    super.companyId,
    required super.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json, String id) {
    return UserModel(
      id: id,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      photoUrl: json['photoUrl'] as String?,
      role: UserRole.values.firstWhere(
        (r) => r.name == json['role'],
        orElse: () => UserRole.jobSeeker,
      ),
      resumeUrl: json['resumeUrl'] as String?,
      headline: json['headline'] as String?,
      skills: (json['skills'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      companyId: json['companyId'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'role': role.name,
      'resumeUrl': resumeUrl,
      'headline': headline,
      'skills': skills,
      'companyId': companyId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserModel.fromEntity(UserEntity e) => UserModel(
        id: e.id,
        name: e.name,
        email: e.email,
        photoUrl: e.photoUrl,
        role: e.role,
        resumeUrl: e.resumeUrl,
        headline: e.headline,
        skills: e.skills,
        companyId: e.companyId,
        createdAt: e.createdAt,
      );
}
