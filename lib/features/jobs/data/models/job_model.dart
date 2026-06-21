import '../../domain/entities/job_entity.dart';
import '../../../../core/constants/app_constants.dart';

/// Data-layer model for a Job. Supports JSON for both:
///  - Firestore documents (read/write the live job catalogue)
///  - The local Hive cache used for offline support
class JobModel extends JobEntity {
  const JobModel({
    required super.id,
    required super.title,
    required super.companyId,
    required super.companyName,
    super.companyLogo,
    required super.location,
    super.isRemote,
    required super.jobType,
    required super.experienceLevel,
    super.minSalary,
    super.maxSalary,
    super.currency,
    required super.description,
    super.responsibilities,
    super.requirements,
    super.skills,
    required super.category,
    required super.postedAt,
    super.deadline,
    super.applicantsCount,
    super.viewsCount,
    super.isActive,
  });

  factory JobModel.fromJson(Map<String, dynamic> json, String id) {
    return JobModel(
      id: id,
      title: json['title'] as String? ?? '',
      companyId: json['companyId'] as String? ?? '',
      companyName: json['companyName'] as String? ?? '',
      companyLogo: json['companyLogo'] as String? ?? '',
      location: json['location'] as String? ?? '',
      isRemote: json['isRemote'] as bool? ?? false,
      jobType: JobType.values.firstWhere((t) => t.name == json['jobType'], orElse: () => JobType.fullTime),
      experienceLevel: ExperienceLevel.values
          .firstWhere((e) => e.name == json['experienceLevel'], orElse: () => ExperienceLevel.entry),
      minSalary: (json['minSalary'] as num?)?.toDouble() ?? 0,
      maxSalary: (json['maxSalary'] as num?)?.toDouble() ?? 0,
      currency: json['currency'] as String? ?? 'USD',
      description: json['description'] as String? ?? '',
      responsibilities: (json['responsibilities'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      requirements: (json['requirements'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      skills: (json['skills'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      category: json['category'] as String? ?? 'General',
      postedAt: DateTime.tryParse(json['postedAt']?.toString() ?? '') ?? DateTime.now(),
      deadline: json['deadline'] != null ? DateTime.tryParse(json['deadline'].toString()) : null,
      applicantsCount: json['applicantsCount'] as int? ?? 0,
      viewsCount: json['viewsCount'] as int? ?? 0,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'companyId': companyId,
      'companyName': companyName,
      'companyLogo': companyLogo,
      'location': location,
      'isRemote': isRemote,
      'jobType': jobType.name,
      'experienceLevel': experienceLevel.name,
      'minSalary': minSalary,
      'maxSalary': maxSalary,
      'currency': currency,
      'description': description,
      'responsibilities': responsibilities,
      'requirements': requirements,
      'skills': skills,
      'category': category,
      'postedAt': postedAt.toIso8601String(),
      'deadline': deadline?.toIso8601String(),
      'applicantsCount': applicantsCount,
      'viewsCount': viewsCount,
      'isActive': isActive,
    };
  }

  factory JobModel.fromEntity(JobEntity e) => JobModel(
        id: e.id,
        title: e.title,
        companyId: e.companyId,
        companyName: e.companyName,
        companyLogo: e.companyLogo,
        location: e.location,
        isRemote: e.isRemote,
        jobType: e.jobType,
        experienceLevel: e.experienceLevel,
        minSalary: e.minSalary,
        maxSalary: e.maxSalary,
        currency: e.currency,
        description: e.description,
        responsibilities: e.responsibilities,
        requirements: e.requirements,
        skills: e.skills,
        category: e.category,
        postedAt: e.postedAt,
        deadline: e.deadline,
        applicantsCount: e.applicantsCount,
        viewsCount: e.viewsCount,
        isActive: e.isActive,
      );
}
