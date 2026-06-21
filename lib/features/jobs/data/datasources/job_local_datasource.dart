import 'dart:convert';
import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/job_model.dart';

/// Caches job listings in a Hive box (as JSON strings) so the job list and
/// last-viewed job details remain available without a connection — this is
/// the backbone of the app's offline support.
abstract class JobLocalDataSource {
  Future<List<JobModel>> getCachedJobs();
  Future<void> cacheJobs(List<JobModel> jobs);
  Future<JobModel?> getCachedJobById(String id);
  Future<void> cacheJob(JobModel job);
  Future<void> clearCache();
}

class JobLocalDataSourceImpl implements JobLocalDataSource {
  final Box<String> box;
  JobLocalDataSourceImpl(this.box);

  static const _listKey = 'cached_job_list';

  @override
  Future<List<JobModel>> getCachedJobs() async {
    try {
      final raw = box.get(_listKey);
      if (raw == null) return [];
      final List decoded = jsonDecode(raw);
      return decoded
          .map((e) => JobModel.fromJson(Map<String, dynamic>.from(e), e['id'] as String))
          .toList();
    } catch (e) {
      throw CacheException(e.toString());
    }
  }

  @override
  Future<void> cacheJobs(List<JobModel> jobs) async {
    final encoded = jsonEncode(jobs.map((j) {
      final map = j.toJson();
      map['id'] = j.id;
      return map;
    }).toList());
    await box.put(_listKey, encoded);
  }

  @override
  Future<JobModel?> getCachedJobById(String id) async {
    final raw = box.get('job_$id');
    if (raw == null) return null;
    final map = Map<String, dynamic>.from(jsonDecode(raw));
    return JobModel.fromJson(map, id);
  }

  @override
  Future<void> cacheJob(JobModel job) async {
    final map = job.toJson();
    await box.put('job_${job.id}', jsonEncode(map));
  }

  @override
  Future<void> clearCache() async {
    await box.clear();
  }
}
