import 'package:equatable/equatable.dart';
import '../../../../core/constants/app_constants.dart';

/// Pure domain representation of an authenticated user — no Firebase
/// or JSON concerns here, keeping the domain layer framework-agnostic.
class UserEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final UserRole role;
  final String? resumeUrl;
  final String? headline;
  final List<String> skills;
  final String? companyId; // set when role == recruiter
  final DateTime createdAt;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    required this.role,
    this.resumeUrl,
    this.headline,
    this.skills = const [],
    this.companyId,
    required this.createdAt,
  });

  UserEntity copyWith({
    String? name,
    String? photoUrl,
    UserRole? role,
    String? resumeUrl,
    String? headline,
    List<String>? skills,
    String? companyId,
  }) {
    return UserEntity(
      id: id,
      name: name ?? this.name,
      email: email,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      resumeUrl: resumeUrl ?? this.resumeUrl,
      headline: headline ?? this.headline,
      skills: skills ?? this.skills,
      companyId: companyId ?? this.companyId,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [id, name, email, photoUrl, role, resumeUrl, headline, skills, companyId];
}
