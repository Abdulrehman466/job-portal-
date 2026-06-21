import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/application_model.dart';

abstract class ApplicationRemoteDataSource {
  Future<String> apply(ApplicationModel application);
  Future<List<ApplicationModel>> getMyApplications(String userId);
  Future<List<ApplicationModel>> getApplicationsForJob(String jobId);
  Future<List<ApplicationModel>> getApplicationsForCompany(String companyId);
  Future<void> updateStatus(String applicationId, ApplicationStatus status, {String? note});
  Future<void> withdraw(String applicationId);
  Future<String> uploadResume(String userId, String filePath, String fileName);
}

class ApplicationRemoteDataSourceImpl implements ApplicationRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseStorage storage;

  ApplicationRemoteDataSourceImpl(this.firestore, this.storage);

  CollectionReference<Map<String, dynamic>> get _apps =>
      firestore.collection(AppConstants.applicationsCollection);

  @override
  Future<String> apply(ApplicationModel application) async {
    try {
      final existing = await _apps
          .where('jobId', isEqualTo: application.jobId)
          .where('applicantId', isEqualTo: application.applicantId)
          .limit(1)
          .get();
      if (existing.docs.isNotEmpty) {
        throw ServerException('You have already applied to this job.');
      }
      final ref = await _apps.add(application.toJson());
      // Bump the job's applicant counter for quick display on job cards.
      await firestore
          .collection(AppConstants.jobsCollection)
          .doc(application.jobId)
          .update({'applicantsCount': FieldValue.increment(1)});
      return ref.id;
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<List<ApplicationModel>> getMyApplications(String userId) async {
    final snap =
        await _apps.where('applicantId', isEqualTo: userId).orderBy('appliedAt', descending: true).get();
    return snap.docs.map((d) => ApplicationModel.fromJson(d.data(), d.id)).toList();
  }

  @override
  Future<List<ApplicationModel>> getApplicationsForJob(String jobId) async {
    final snap = await _apps.where('jobId', isEqualTo: jobId).orderBy('appliedAt', descending: true).get();
    return snap.docs.map((d) => ApplicationModel.fromJson(d.data(), d.id)).toList();
  }

  @override
  Future<List<ApplicationModel>> getApplicationsForCompany(String companyId) async {
    // Joins on jobs created by this company; for simplicity in this demo we
    // store companyId redundantly on each application going forward, but
    // fall back to a jobIds lookup for safety.
    final jobsSnap = await firestore
        .collection(AppConstants.jobsCollection)
        .where('companyId', isEqualTo: companyId)
        .get();
    final jobIds = jobsSnap.docs.map((d) => d.id).toList();
    if (jobIds.isEmpty) return [];

    final chunks = <List<String>>[];
    for (var i = 0; i < jobIds.length; i += 10) {
      chunks.add(jobIds.sublist(i, i + 10 > jobIds.length ? jobIds.length : i + 10));
    }

    final results = <ApplicationModel>[];
    for (final chunk in chunks) {
      final snap = await _apps.where('jobId', whereIn: chunk).get();
      results.addAll(snap.docs.map((d) => ApplicationModel.fromJson(d.data(), d.id)));
    }
    results.sort((a, b) => b.appliedAt.compareTo(a.appliedAt));
    return results;
  }

  @override
  Future<void> updateStatus(String applicationId, ApplicationStatus status, {String? note}) async {
    final event = {'status': status.name, 'date': DateTime.now().toIso8601String(), 'note': note};
    await _apps.doc(applicationId).update({
      'status': status.name,
      'updatedAt': DateTime.now().toIso8601String(),
      'timeline': FieldValue.arrayUnion([event]),
    });
  }

  @override
  Future<void> withdraw(String applicationId) async {
    await _apps.doc(applicationId).update({
      'status': ApplicationStatus.withdrawn.name,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<String> uploadResume(String userId, String filePath, String fileName) async {
    try {
      final ref = storage.ref().child('${AppConstants.resumeStoragePath}/$userId/$fileName');
      await ref.putFile(File(filePath));
      return await ref.getDownloadURL();
    } catch (e) {
      throw ServerException('Resume upload failed: $e');
    }
  }
}
