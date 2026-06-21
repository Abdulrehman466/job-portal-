import '../../domain/entities/application_entity.dart';
import '../../../../core/constants/app_constants.dart';

class ApplicationModel extends ApplicationEntity {
  const ApplicationModel({
    required super.id,
    required super.jobId,
    required super.jobTitle,
    required super.companyName,
    super.companyLogo,
    required super.applicantId,
    required super.applicantName,
    required super.applicantEmail,
    required super.resumeUrl,
    super.coverLetter,
    super.status,
    required super.appliedAt,
    required super.updatedAt,
    super.timeline,
  });

  factory ApplicationModel.fromJson(Map<String, dynamic> json, String id) {
    return ApplicationModel(
      id: id,
      jobId: json['jobId'] ?? '',
      jobTitle: json['jobTitle'] ?? '',
      companyName: json['companyName'] ?? '',
      companyLogo: json['companyLogo'] ?? '',
      applicantId: json['applicantId'] ?? '',
      applicantName: json['applicantName'] ?? '',
      applicantEmail: json['applicantEmail'] ?? '',
      resumeUrl: json['resumeUrl'] ?? '',
      coverLetter: json['coverLetter'],
      status: ApplicationStatus.values
          .firstWhere((s) => s.name == json['status'], orElse: () => ApplicationStatus.applied),
      appliedAt: DateTime.tryParse(json['appliedAt']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? DateTime.now(),
      timeline: (json['timeline'] as List? ?? [])
          .map((e) => ApplicationStatusEvent.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'jobId': jobId,
        'jobTitle': jobTitle,
        'companyName': companyName,
        'companyLogo': companyLogo,
        'applicantId': applicantId,
        'applicantName': applicantName,
        'applicantEmail': applicantEmail,
        'resumeUrl': resumeUrl,
        'coverLetter': coverLetter,
        'status': status.name,
        'appliedAt': appliedAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'timeline': timeline.map((e) => e.toJson()).toList(),
      };

  factory ApplicationModel.fromEntity(ApplicationEntity e) => ApplicationModel(
        id: e.id,
        jobId: e.jobId,
        jobTitle: e.jobTitle,
        companyName: e.companyName,
        companyLogo: e.companyLogo,
        applicantId: e.applicantId,
        applicantName: e.applicantName,
        applicantEmail: e.applicantEmail,
        resumeUrl: e.resumeUrl,
        coverLetter: e.coverLetter,
        status: e.status,
        appliedAt: e.appliedAt,
        updatedAt: e.updatedAt,
        timeline: e.timeline,
      );
}
