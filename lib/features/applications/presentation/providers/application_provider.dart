import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/application_remote_datasource.dart';
import '../../data/repositories/application_repository_impl.dart';
import '../../domain/entities/application_entity.dart';
import '../../domain/repositories/application_repository.dart';

final firebaseStorageProvider = Provider<FirebaseStorage>((ref) => FirebaseStorage.instance);

final applicationRemoteDataSourceProvider = Provider<ApplicationRemoteDataSource>((ref) {
  return ApplicationRemoteDataSourceImpl(ref.watch(firestoreProvider), ref.watch(firebaseStorageProvider));
});

final applicationRepositoryProvider = Provider<ApplicationRepository>((ref) {
  return ApplicationRepositoryImpl(ref.watch(applicationRemoteDataSourceProvider));
});

/// All applications submitted by the currently signed-in job seeker —
/// powers the "My Applications" tracking screen.
final myApplicationsProvider = FutureProvider<List<ApplicationEntity>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  final result = await ref.watch(applicationRepositoryProvider).getMyApplications(user.id);
  return result.when(success: (apps) => apps, failure: (_) => []);
});

/// All applicants for a single job — used by the recruiter dashboard.
final applicantsForJobProvider = FutureProvider.family<List<ApplicationEntity>, String>((ref, jobId) async {
  final result = await ref.watch(applicationRepositoryProvider).getApplicationsForJob(jobId);
  return result.when(success: (apps) => apps, failure: (_) => []);
});

/// All applicants across every job posted by a recruiter's company.
final applicantsForCompanyProvider = FutureProvider.family<List<ApplicationEntity>, String>((ref, companyId) async {
  final result = await ref.watch(applicationRepositoryProvider).getApplicationsForCompany(companyId);
  return result.when(success: (apps) => apps, failure: (_) => []);
});

class ApplicationController extends StateNotifier<AsyncValue<void>> {
  final ApplicationRepository repository;
  ApplicationController(this.repository) : super(const AsyncData(null));

  Future<bool> apply(ApplicationEntity application) async {
    state = const AsyncLoading();
    final result = await repository.apply(application);
    return result.when(
      success: (_) {
        state = const AsyncData(null);
        return true;
      },
      failure: (f) {
        state = AsyncError(f.message, StackTrace.current);
        return false;
      },
    );
  }

  Future<String?> uploadResume(String userId, String filePath, String fileName) async {
    state = const AsyncLoading();
    final result = await repository.uploadResume(userId, filePath, fileName);
    return result.when(
      success: (url) {
        state = const AsyncData(null);
        return url;
      },
      failure: (f) {
        state = AsyncError(f.message, StackTrace.current);
        return null;
      },
    );
  }

  Future<void> updateStatus(String applicationId, ApplicationStatus status, {String? note}) async {
    await repository.updateStatus(applicationId, status, note: note);
  }

  Future<void> withdraw(String applicationId) async {
    await repository.withdraw(applicationId);
  }
}

final applicationControllerProvider = StateNotifierProvider<ApplicationController, AsyncValue<void>>((ref) {
  return ApplicationController(ref.watch(applicationRepositoryProvider));
});
