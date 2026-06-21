import 'package:equatable/equatable.dart';
import '../../../../core/constants/app_constants.dart';

class ApplicationEntity extends Equatable {
  final String id;
  final String jobId;
  final String jobTitle;
  final String companyName;
  final String companyLogo;
  final String applicantId;
  final String applicantName;
  final String applicantEmail;
  final String resumeUrl;
  final String? coverLetter;
  final ApplicationStatus status;
  final DateTime appliedAt;
  final DateTime updatedAt;
  final List<ApplicationStatusEvent> timeline;

  const ApplicationEntity({
    required this.id,
    required this.jobId,
    required this.jobTitle,
    required this.companyName,
    this.companyLogo = '',
    required this.applicantId,
    required this.applicantName,
    required this.applicantEmail,
    required this.resumeUrl,
    this.coverLetter,
    this.status = ApplicationStatus.applied,
    required this.appliedAt,
    required this.updatedAt,
    this.timeline = const [],
  });

  ApplicationEntity copyWith({ApplicationStatus? status, DateTime? updatedAt, List<ApplicationStatusEvent>? timeline}) {
    return ApplicationEntity(
      id: id,
      jobId: jobId,
      jobTitle: jobTitle,
      companyName: companyName,
      companyLogo: companyLogo,
      applicantId: applicantId,
      applicantName: applicantName,
      applicantEmail: applicantEmail,
      resumeUrl: resumeUrl,
      coverLetter: coverLetter,
      status: status ?? this.status,
      appliedAt: appliedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      timeline: timeline ?? this.timeline,
    );
  }

  @override
  List<Object?> get props => [id, jobId, applicantId, status, updatedAt];
}

class ApplicationStatusEvent extends Equatable {
  final ApplicationStatus status;
  final DateTime date;
  final String? note;

  const ApplicationStatusEvent({required this.status, required this.date, this.note});

  factory ApplicationStatusEvent.fromJson(Map<String, dynamic> json) => ApplicationStatusEvent(
        status: ApplicationStatus.values.firstWhere((s) => s.name == json['status'],
            orElse: () => ApplicationStatus.applied),
        date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
        note: json['note'] as String?,
      );

  Map<String, dynamic> toJson() => {'status': status.name, 'date': date.toIso8601String(), 'note': note};

  @override
  List<Object?> get props => [status, date];
}
