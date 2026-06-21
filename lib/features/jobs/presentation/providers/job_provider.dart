import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/providers/connectivity_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/external_job_api_datasource.dart';
import '../../data/datasources/job_local_datasource.dart';
import '../../data/datasources/job_remote_datasource.dart';
import '../../data/repositories/job_repository_impl.dart';
import '../../domain/entities/job_entity.dart';
import '../../domain/entities/job_filter.dart';
import '../../domain/repositories/job_repository.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final jobHiveBoxProvider = Provider<Box<String>>((ref) {
  return Hive.box<String>(AppConstants.jobsCacheBox);
});

final jobRemoteDataSourceProvider = Provider<JobRemoteDataSource>((ref) {
  return JobRemoteDataSourceImpl(ref.watch(firestoreProvider));
});

final externalJobApiDataSourceProvider = Provider<ExternalJobApiDataSource>((ref) {
  return ExternalJobApiDataSourceImpl(ref.watch(apiClientProvider));
});

final jobLocalDataSourceProvider = Provider<JobLocalDataSource>((ref) {
  return JobLocalDataSourceImpl(ref.watch(jobHiveBoxProvider));
});

final jobRepositoryProvider = Provider<JobRepository>((ref) {
  return JobRepositoryImpl(
    remote: ref.watch(jobRemoteDataSourceProvider),
    externalApi: ref.watch(externalJobApiDataSourceProvider),
    local: ref.watch(jobLocalDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

/// Holds the currently-active search/filter criteria. Both the search bar
/// and the advanced-filter bottom sheet read/write this single provider.
final jobFilterProvider = StateProvider<JobFilter>((ref) => const JobFilter());

/// Paginated job-list state: jobs so far, current page, loading/error flags.
class JobListState {
  final List<JobEntity> jobs;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final String? error;
  final int page;

  const JobListState({
    this.jobs = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.error,
    this.page = 1,
  });

  JobListState copyWith({
    List<JobEntity>? jobs,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    String? error,
    bool clearError = false,
    int? page,
  }) {
    return JobListState(
      jobs: jobs ?? this.jobs,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      error: clearError ? null : (error ?? this.error),
      page: page ?? this.page,
    );
  }
}

class JobListController extends StateNotifier<JobListState> {
  final JobRepository repository;
  JobFilter _filter;

  JobListController(this.repository, this._filter) : super(const JobListState()) {
    loadInitial();
  }

  void updateFilter(JobFilter filter) {
    _filter = filter;
    loadInitial();
  }

  Future<void> loadInitial() async {
    state = state.copyWith(isLoading: true, clearError: true, page: 1);
    final result = await repository.getJobs(filter: _filter, page: 1, pageSize: AppConstants.jobsPageSize);
    result.when(
      success: (jobs) => state = state.copyWith(
        jobs: jobs,
        isLoading: false,
        hasMore: jobs.length >= AppConstants.jobsPageSize,
        page: 1,
      ),
      failure: (f) => state = state.copyWith(isLoading: false, error: f.message),
    );
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;
    state = state.copyWith(isLoadingMore: true);
    final nextPage = state.page + 1;
    final result =
        await repository.getJobs(filter: _filter, page: nextPage, pageSize: AppConstants.jobsPageSize);
    result.when(
      success: (jobs) => state = state.copyWith(
        jobs: [...state.jobs, ...jobs],
        isLoadingMore: false,
        hasMore: jobs.length >= AppConstants.jobsPageSize,
        page: nextPage,
      ),
      failure: (f) => state = state.copyWith(isLoadingMore: false, error: f.message),
    );
  }

  Future<void> refresh() => loadInitial();
}

final jobListControllerProvider = StateNotifierProvider<JobListController, JobListState>((ref) {
  final filter = ref.watch(jobFilterProvider);
  return JobListController(ref.watch(jobRepositoryProvider), filter);
});

final featuredJobsProvider = FutureProvider<List<JobEntity>>((ref) async {
  final result = await ref.watch(jobRepositoryProvider).getFeaturedJobs();
  return result.when(success: (jobs) => jobs, failure: (_) => []);
});

final jobDetailProvider = FutureProvider.family<JobEntity?, String>((ref, id) async {
  final result = await ref.watch(jobRepositoryProvider).getJobById(id);
  // Fire-and-forget analytics view increment (skip external/REST-sourced jobs,
  // which have no corresponding Firestore document to update).
  if (!id.startsWith('ext_')) {
    ref.read(jobRepositoryProvider).incrementViewCount(id);
  }
  return result.when(success: (job) => job, failure: (_) => null);
});

final companyJobsProvider = FutureProvider.family<List<JobEntity>, String>((ref, companyId) async {
  final result = await ref.watch(jobRepositoryProvider).getJobsByCompany(companyId);
  return result.when(success: (jobs) => jobs, failure: (_) => []);
});
