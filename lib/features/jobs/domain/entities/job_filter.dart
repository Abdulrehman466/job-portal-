import 'package:equatable/equatable.dart';
import '../../../../core/constants/app_constants.dart';

/// Encapsulates every advanced filter/search criterion in one immutable
/// object, so a single provider can hold "current filters" state and both
/// the search bar and the filter sheet mutate the same source of truth.
class JobFilter extends Equatable {
  final String query;
  final String? location;
  final bool remoteOnly;
  final List<JobType> jobTypes;
  final List<ExperienceLevel> experienceLevels;
  final double? minSalary;
  final String? category;
  final String sortBy; // 'recent' | 'salary_high' | 'salary_low' | 'relevance'

  const JobFilter({
    this.query = '',
    this.location,
    this.remoteOnly = false,
    this.jobTypes = const [],
    this.experienceLevels = const [],
    this.minSalary,
    this.category,
    this.sortBy = 'recent',
  });

  bool get isEmpty =>
      query.isEmpty &&
      location == null &&
      !remoteOnly &&
      jobTypes.isEmpty &&
      experienceLevels.isEmpty &&
      minSalary == null &&
      category == null;

  int get activeFilterCount =>
      (location != null ? 1 : 0) +
      (remoteOnly ? 1 : 0) +
      jobTypes.length +
      experienceLevels.length +
      (minSalary != null ? 1 : 0) +
      (category != null ? 1 : 0);

  JobFilter copyWith({
    String? query,
    String? location,
    bool? remoteOnly,
    List<JobType>? jobTypes,
    List<ExperienceLevel>? experienceLevels,
    double? minSalary,
    String? category,
    String? sortBy,
    bool clearLocation = false,
    bool clearCategory = false,
    bool clearMinSalary = false,
  }) {
    return JobFilter(
      query: query ?? this.query,
      location: clearLocation ? null : (location ?? this.location),
      remoteOnly: remoteOnly ?? this.remoteOnly,
      jobTypes: jobTypes ?? this.jobTypes,
      experienceLevels: experienceLevels ?? this.experienceLevels,
      minSalary: clearMinSalary ? null : (minSalary ?? this.minSalary),
      category: clearCategory ? null : (category ?? this.category),
      sortBy: sortBy ?? this.sortBy,
    );
  }

  @override
  List<Object?> get props =>
      [query, location, remoteOnly, jobTypes, experienceLevels, minSalary, category, sortBy];
}
