import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/job_filter.dart';
import '../models/job_model.dart';

/// Primary job catalogue, backed by Firestore. Recruiters post/edit/delete
/// jobs here; job-seekers query it with filters & pagination.
abstract class JobRemoteDataSource {
  Future<List<JobModel>> getJobs({required JobFilter filter, int page = 1, int pageSize = 15});
  Future<JobModel> getJobById(String id);
  Future<List<JobModel>> getFeaturedJobs();
  Future<List<JobModel>> getJobsByCompany(String companyId);
  Future<String> postJob(JobModel job);
  Future<void> updateJob(JobModel job);
  Future<void> deleteJob(String id);
  Future<void> incrementViewCount(String id);
}

class JobRemoteDataSourceImpl implements JobRemoteDataSource {
  final FirebaseFirestore firestore;
  JobRemoteDataSourceImpl(this.firestore);

  CollectionReference<Map<String, dynamic>> get _jobs =>
      firestore.collection(AppConstants.jobsCollection);

  @override
  Future<List<JobModel>> getJobs({required JobFilter filter, int page = 1, int pageSize = 15}) async {
    try {
      Query<Map<String, dynamic>> q = _jobs.where('isActive', isEqualTo: true);

      if (filter.remoteOnly) q = q.where('isRemote', isEqualTo: true);
      if (filter.category != null) q = q.where('category', isEqualTo: filter.category);
      if (filter.jobTypes.isNotEmpty) {
        q = q.where('jobType', whereIn: filter.jobTypes.map((t) => t.name).toList());
      }

      switch (filter.sortBy) {
        case 'salary_high':
          q = q.orderBy('maxSalary', descending: true);
          break;
        case 'salary_low':
          q = q.orderBy('minSalary');
          break;
        default:
          q = q.orderBy('postedAt', descending: true);
      }

      q = q.limit(pageSize);
      final snap = await q.get();
      var jobs = snap.docs.map((d) => JobModel.fromJson(d.data(), d.id)).toList();

      // Client-side filtering for free-text search & criteria Firestore
      // can't efficiently index (keeps the demo backend-agnostic).
      if (filter.query.isNotEmpty) {
        final q2 = filter.query.toLowerCase();
        jobs = jobs.where((j) =>
            j.title.toLowerCase().contains(q2) ||
            j.companyName.toLowerCase().contains(q2) ||
            j.skills.any((s) => s.toLowerCase().contains(q2))).toList();
      }
      if (filter.location != null && filter.location!.isNotEmpty) {
        jobs = jobs.where((j) => j.location.toLowerCase().contains(filter.location!.toLowerCase())).toList();
      }
      if (filter.experienceLevels.isNotEmpty) {
        jobs = jobs.where((j) => filter.experienceLevels.contains(j.experienceLevel)).toList();
      }
      if (filter.minSalary != null) {
        jobs = jobs.where((j) => j.maxSalary >= filter.minSalary!).toList();
      }

      return jobs;
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<JobModel> getJobById(String id) async {
    final doc = await _jobs.doc(id).get();
    if (!doc.exists) throw ServerException('Job not found.');
    return JobModel.fromJson(doc.data()!, doc.id);
  }

  @override
  Future<List<JobModel>> getFeaturedJobs() async {
    final snap = await _jobs
        .where('isActive', isEqualTo: true)
        .orderBy('viewsCount', descending: true)
        .limit(10)
        .get();
    return snap.docs.map((d) => JobModel.fromJson(d.data(), d.id)).toList();
  }

  @override
  Future<List<JobModel>> getJobsByCompany(String companyId) async {
    final snap = await _jobs.where('companyId', isEqualTo: companyId).orderBy('postedAt', descending: true).get();
    return snap.docs.map((d) => JobModel.fromJson(d.data(), d.id)).toList();
  }

  @override
  Future<String> postJob(JobModel job) async {
    final ref = await _jobs.add(job.toJson());
    return ref.id;
  }

  @override
  Future<void> updateJob(JobModel job) async {
    await _jobs.doc(job.id).update(job.toJson());
  }

  @override
  Future<void> deleteJob(String id) async {
    await _jobs.doc(id).delete();
  }

  @override
  Future<void> incrementViewCount(String id) async {
    await _jobs.doc(id).update({'viewsCount': FieldValue.increment(1)});
  }
}
