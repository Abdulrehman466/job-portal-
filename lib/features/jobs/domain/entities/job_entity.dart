import 'package:equatable/equatable.dart';
import '../../../../core/constants/app_constants.dart';

class JobEntity extends Equatable {
  final String id;
  final String title;
  final String companyId;
  final String companyName;
  final String companyLogo;
  final String location;
  final bool isRemote;
  final JobType jobType;
  final ExperienceLevel experienceLevel;
  final double minSalary;
  final double maxSalary;
  final String currency;
  final String description;
  final List<String> responsibilities;
  final List<String> requirements;
  final List<String> skills;
  final String category;
  final DateTime postedAt;
  final DateTime? deadline;
  final int applicantsCount;
  final int viewsCount;
  final bool isActive;

  const JobEntity({
    required this.id,
    required this.title,
    required this.companyId,
    required this.companyName,
    this.companyLogo = '',
    required this.location,
    this.isRemote = false,
    required this.jobType,
    required this.experienceLevel,
    this.minSalary = 0,
    this.maxSalary = 0,
    this.currency = 'USD',
    required this.description,
    this.responsibilities = const [],
    this.requirements = const [],
    this.skills = const [],
    required this.category,
    required this.postedAt,
    this.deadline,
    this.applicantsCount = 0,
    this.viewsCount = 0,
    this.isActive = true,
  });

  String get salaryRange {
    if (minSalary == 0 && maxSalary == 0) return 'Not disclosed';
    final fmt = (double v) => v >= 1000 ? '${(v / 1000).toStringAsFixed(0)}k' : v.toStringAsFixed(0);
    return '$currency ${fmt(minSalary)} - ${fmt(maxSalary)}';
  }

  @override
  List<Object?> get props => [id, title, companyId, location, jobType, postedAt, isActive];
}
