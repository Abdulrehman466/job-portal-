import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/application_entity.dart';
import '../../domain/repositories/application_repository.dart';
import '../datasources/application_remote_datasource.dart';
import '../models/application_model.dart';

class ApplicationRepositoryImpl implements ApplicationRepository {
  final ApplicationRemoteDataSource remote;
  ApplicationRepositoryImpl(this.remote);

  @override
  Future<Result<String>> apply(ApplicationEntity application) async {
    try {
      final id = await remote.apply(ApplicationModel.fromEntity(application));
      return Success(id);
    } on ServerException catch (e) {
      return Error(ServerFailure(e.message));
    }
  }

  @override
  Future<Result<List<ApplicationEntity>>> getMyApplications(String userId) async {
    try {
      return Success(await remote.getMyApplications(userId));
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<ApplicationEntity>>> getApplicationsForJob(String jobId) async {
    try {
      return Success(await remote.getApplicationsForJob(jobId));
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<ApplicationEntity>>> getApplicationsForCompany(String companyId) async {
    try {
      return Success(await remote.getApplicationsForCompany(companyId));
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> updateStatus(String applicationId, ApplicationStatus status, {String? note}) async {
    try {
      await remote.updateStatus(applicationId, status, note: note);
      return const Success(null);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> withdraw(String applicationId) async {
    try {
      await remote.withdraw(applicationId);
      return const Success(null);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<String>> uploadResume(String userId, String filePath, String fileName) async {
    try {
      final url = await remote.uploadResume(userId, filePath, fileName);
      return Success(url);
    } on ServerException catch (e) {
      return Error(StorageFailure(e.message));
    }
  }
}
