import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/result.dart';
import '../entities/application_entity.dart';

abstract class ApplicationRepository {
  Future<Result<String>> apply(ApplicationEntity application);
  Future<Result<List<ApplicationEntity>>> getMyApplications(String userId);
  Future<Result<List<ApplicationEntity>>> getApplicationsForJob(String jobId);
  Future<Result<List<ApplicationEntity>>> getApplicationsForCompany(String companyId);
  Future<Result<void>> updateStatus(String applicationId, ApplicationStatus status, {String? note});
  Future<Result<void>> withdraw(String applicationId);
  Future<Result<String>> uploadResume(String userId, String filePath, String fileName);
}
