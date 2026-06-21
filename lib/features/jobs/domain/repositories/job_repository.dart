import '../../../../core/utils/result.dart';
import '../entities/job_entity.dart';
import '../entities/job_filter.dart';

abstract class JobRepository {
  /// Fetches a page of jobs matching [filter]. When offline, implementations
  /// should transparently fall back to the local Hive cache.
  Future<Result<List<JobEntity>>> getJobs({
    required JobFilter filter,
    int page = 1,
    int pageSize = 15,
  });

  Future<Result<JobEntity>> getJobById(String id);

  Future<Result<List<JobEntity>>> getFeaturedJobs();

  Future<Result<List<JobEntity>>> getJobsByCompany(String companyId);

  Future<Result<String>> postJob(JobEntity job);

  Future<Result<void>> updateJob(JobEntity job);

  Future<Result<void>> deleteJob(String id);

  Future<Result<void>> incrementViewCount(String id);
}
