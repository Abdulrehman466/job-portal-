import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../jobs/domain/entities/job_entity.dart';
import '../../../jobs/presentation/providers/job_provider.dart';
import '../../../applications/domain/entities/application_entity.dart';
import '../../../applications/presentation/providers/application_provider.dart';
import '../../../../core/constants/app_constants.dart';

/// All jobs posted by the signed-in recruiter's company — powers the
/// recruiter dashboard's "My job postings" list.
final myPostedJobsProvider = FutureProvider<List<JobEntity>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user?.companyId == null) return [];
  return ref.watch(companyJobsProvider(user!.companyId!).future);
});

/// Aggregated analytics derived from the recruiter's jobs + their
/// applicants — computed client-side from already-fetched data so no
/// extra backend aggregation endpoint is required for this demo.
class RecruiterAnalytics {
  final int totalJobs;
  final int activeJobs;
  final int totalApplicants;
  final int totalViews;
  final Map<ApplicationStatus, int> statusBreakdown;
  final Map<String, int> applicantsPerJob;
  final List<MapEntry<DateTime, int>> applicationsOverTime;

  const RecruiterAnalytics({
    required this.totalJobs,
    required this.activeJobs,
    required this.totalApplicants,
    required this.totalViews,
    required this.statusBreakdown,
    required this.applicantsPerJob,
    required this.applicationsOverTime,
  });

  static const empty = RecruiterAnalytics(
    totalJobs: 0,
    activeJobs: 0,
    totalApplicants: 0,
    totalViews: 0,
    statusBreakdown: {},
    applicantsPerJob: {},
    applicationsOverTime: [],
  );
}

final recruiterAnalyticsProvider = FutureProvider<RecruiterAnalytics>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user?.companyId == null) return RecruiterAnalytics.empty;

  final jobs = await ref.watch(companyJobsProvider(user!.companyId!).future);
  final applicants = await ref.watch(applicantsForCompanyProvider(user.companyId!).future);

  final statusBreakdown = <ApplicationStatus, int>{};
  for (final a in applicants) {
    statusBreakdown[a.status] = (statusBreakdown[a.status] ?? 0) + 1;
  }

  final applicantsPerJob = <String, int>{};
  for (final j in jobs) {
    applicantsPerJob[j.title] = applicants.where((a) => a.jobId == j.id).length;
  }

  // Bucket applications by day for the last 14 days to drive a trend chart.
  final now = DateTime.now();
  final buckets = <DateTime, int>{};
  for (int i = 13; i >= 0; i--) {
    final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
    buckets[day] = 0;
  }
  for (final a in applicants) {
    final day = DateTime(a.appliedAt.year, a.appliedAt.month, a.appliedAt.day);
    if (buckets.containsKey(day)) buckets[day] = buckets[day]! + 1;
  }

  return RecruiterAnalytics(
    totalJobs: jobs.length,
    activeJobs: jobs.where((j) => j.isActive).length,
    totalApplicants: applicants.length,
    totalViews: jobs.fold(0, (sum, j) => sum + j.viewsCount),
    statusBreakdown: statusBreakdown,
    applicantsPerJob: applicantsPerJob,
    applicationsOverTime: buckets.entries.toList(),
  );
});
