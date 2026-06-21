import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../jobs/domain/entities/job_entity.dart';
import '../../../jobs/presentation/providers/job_provider.dart';

final bookmarkHiveBoxProvider = Provider<Box<bool>>((ref) {
  return Hive.box<bool>(AppConstants.bookmarksBox);
});

/// Bookmarks are kept in two places: Hive (instant local toggle + offline
/// availability) and Firestore (so saved jobs sync across the user's
/// devices). Hive is the source of truth for the UI; Firestore syncs in
/// the background whenever the user is signed in & online.
class BookmarkController extends StateNotifier<Set<String>> {
  final Box<bool> box;
  final FirebaseFirestore firestore;
  final Ref ref;

  BookmarkController(this.box, this.firestore, this.ref) : super({}) {
    state = box.keys.cast<String>().where((k) => box.get(k) == true).toSet();
  }

  Future<void> toggle(String jobId) async {
    final isBookmarked = state.contains(jobId);
    if (isBookmarked) {
      await box.delete(jobId);
      state = {...state}..remove(jobId);
    } else {
      await box.put(jobId, true);
      state = {...state, jobId};
    }

    final user = ref.read(currentUserProvider);
    if (user != null) {
      final ref0 = firestore
          .collection(AppConstants.usersCollection)
          .doc(user.id)
          .collection(AppConstants.bookmarksCollection)
          .doc(jobId);
      if (isBookmarked) {
        ref0.delete();
      } else {
        ref0.set({'jobId': jobId, 'savedAt': DateTime.now().toIso8601String()});
      }
    }
  }

  bool isBookmarked(String jobId) => state.contains(jobId);
}

final bookmarkControllerProvider = StateNotifierProvider<BookmarkController, Set<String>>((ref) {
  return BookmarkController(ref.watch(bookmarkHiveBoxProvider), ref.watch(firestoreProvider), ref);
});

final isBookmarkedProvider = Provider.family<bool, String>((ref, jobId) {
  return ref.watch(bookmarkControllerProvider).contains(jobId);
});

/// Resolves full [JobEntity] objects for every bookmarked job id, reusing
/// the job detail provider/cache so no duplicate fetch logic is needed.
final bookmarkedJobsProvider = FutureProvider<List<JobEntity>>((ref) async {
  final ids = ref.watch(bookmarkControllerProvider);
  final repo = ref.watch(jobRepositoryProvider);
  final jobs = <JobEntity>[];
  for (final id in ids) {
    final result = await repo.getJobById(id);
    result.when(success: (job) => jobs.add(job), failure: (_) {});
  }
  jobs.sort((a, b) => b.postedAt.compareTo(a.postedAt));
  return jobs;
});
