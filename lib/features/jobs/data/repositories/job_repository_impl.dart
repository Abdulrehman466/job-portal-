import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/job_entity.dart';
import '../../domain/entities/job_filter.dart';
import '../../domain/repositories/job_repository.dart';
import '../datasources/external_job_api_datasource.dart';
import '../datasources/job_local_datasource.dart';
import '../datasources/job_remote_datasource.dart';
import '../models/job_model.dart';

/// Orchestrates three data sources:
///  1. [JobRemoteDataSource]   - Firestore catalogue (primary, supports writes)
///  2. [ExternalJobApiDataSource] - plain REST aggregator (read-only, supplemental)
///  3. [JobLocalDataSource]    - Hive cache (offline fallback)
///
/// Online: queries Firestore (+ merges external REST results for the main
/// feed when there's no active filter), then refreshes the cache.
/// Offline: serves straight from the Hive cache.
class JobRepositoryImpl implements JobRepository {
  final JobRemoteDataSource remote;
  final ExternalJobApiDataSource externalApi;
  final JobLocalDataSource local;
  final NetworkInfo networkInfo;

  JobRepositoryImpl({
    required this.remote,
    required this.externalApi,
    required this.local,
    required this.networkInfo,
  });

  @override
  Future<Result<List<JobEntity>>> getJobs({required JobFilter filter, int page = 1, int pageSize = 15}) async {
    final online = await networkInfo.isConnected;

    if (!online) {
      try {
        final cached = await local.getCachedJobs();
        if (cached.isEmpty) return const Error(NetworkFailure('No internet & no cached jobs yet.'));
        return Success(_applyClientFilter(cached, filter));
      } on CacheException catch (e) {
        return Error(CacheFailure(e.message));
      }
    }

    try {
      final firestoreJobs = await remote.getJobs(filter: filter, page: page, pageSize: pageSize);

      List<JobModel> combined = firestoreJobs;
      // Supplement the first page of an unfiltered feed with external REST
      // listings so the catalogue feels populated even with few recruiter posts.
      if (page == 1 && filter.isEmpty) {
        try {
          final external = await externalApi.fetchExternalJobs(page: page);
          combined = [...firestoreJobs, ...external];
        } catch (_) {
          // External REST source is best-effort; ignore failures silently.
        }
      }

      await local.cacheJobs(combined);
      return Success(combined);
    } on ServerException catch (e) {
      // Network blip mid-flight -> fall back to cache rather than erroring out.
      final cached = await local.getCachedJobs();
      if (cached.isNotEmpty) return Success(_applyClientFilter(cached, filter));
      return Error(ServerFailure(e.message));
    }
  }

  List<JobEntity> _applyClientFilter(List<JobModel> jobs, JobFilter filter) {
    var result = jobs.where((j) => j.isActive).toList();
    if (filter.query.isNotEmpty) {
      final q = filter.query.toLowerCase();
      result = result.where((j) => j.title.toLowerCase().contains(q) || j.companyName.toLowerCase().contains(q)).toList();
    }
    if (filter.remoteOnly) result = result.where((j) => j.isRemote).toList();
    if (filter.jobTypes.isNotEmpty) result = result.where((j) => filter.jobTypes.contains(j.jobType)).toList();
    if (filter.experienceLevels.isNotEmpty) {
      result = result.where((j) => filter.experienceLevels.contains(j.experienceLevel)).toList();
    }
    return result;
  }

  @override
  Future<Result<JobEntity>> getJobById(String id) async {
    final online = await networkInfo.isConnected;
    try {
      if (online && !id.startsWith('ext_')) {
        final job = await remote.getJobById(id);
        await local.cacheJob(job);
        return Success(job);
      }
      final cached = await local.getCachedJobById(id);
      if (cached != null) return Success(cached);
      return const Error(NetworkFailure('Job details unavailable offline.'));
    } on ServerException catch (e) {
      final cached = await local.getCachedJobById(id);
      if (cached != null) return Success(cached);
      return Error(ServerFailure(e.message));
    }
  }

  @override
  Future<Result<List<JobEntity>>> getFeaturedJobs() async {
    try {
      final jobs = await remote.getFeaturedJobs();
      return Success(jobs);
    } on ServerException catch (e) {
      return Error(ServerFailure(e.message));
    }
  }

  @override
  Future<Result<List<JobEntity>>> getJobsByCompany(String companyId) async {
    try {
      final jobs = await remote.getJobsByCompany(companyId);
      return Success(jobs);
    } on ServerException catch (e) {
      return Error(ServerFailure(e.message));
    }
  }

  @override
  Future<Result<String>> postJob(JobEntity job) async {
    try {
      final id = await remote.postJob(JobModel.fromEntity(job));
      return Success(id);
    } on ServerException catch (e) {
      return Error(ServerFailure(e.message));
    }
  }

  @override
  Future<Result<void>> updateJob(JobEntity job) async {
    try {
      await remote.updateJob(JobModel.fromEntity(job));
      return const Success(null);
    } on ServerException catch (e) {
      return Error(ServerFailure(e.message));
    }
  }

  @override
  Future<Result<void>> deleteJob(String id) async {
    try {
      await remote.deleteJob(id);
      return const Success(null);
    } on ServerException catch (e) {
      return Error(ServerFailure(e.message));
    }
  }

  @override
  Future<Result<void>> incrementViewCount(String id) async {
    try {
      await remote.incrementViewCount(id);
      return const Success(null);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }
}
