import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/job_model.dart';

/// Demonstrates consuming a plain REST API (as opposed to Firestore) —
/// e.g. an external job-board aggregator — and normalizing its response
/// into the same [JobModel] used throughout the app. Point [ApiClient]'s
/// baseUrl at any REST job-search API (Remotive, Adzuna, your own backend,
/// etc.) and adjust the field mapping in [_fromExternalJson] accordingly.
abstract class ExternalJobApiDataSource {
  Future<List<JobModel>> fetchExternalJobs({String? query, int page = 1});
}

class ExternalJobApiDataSourceImpl implements ExternalJobApiDataSource {
  final ApiClient apiClient;
  ExternalJobApiDataSourceImpl(this.apiClient);

  @override
  Future<List<JobModel>> fetchExternalJobs({String? query, int page = 1}) async {
    try {
      final response = await apiClient.get(
        '/jobs',
        query: {
          if (query != null && query.isNotEmpty) 'search': query,
          'page': page,
          'limit': AppConstants.jobsPageSize,
        },
      );

      final List data = response.data['results'] ?? response.data['jobs'] ?? [];
      return data.map((e) => _fromExternalJson(Map<String, dynamic>.from(e))).toList();
    } catch (e) {
      // Network/parsing failure -> bubble up as a typed exception so the
      // repository can decide whether to fall back to cache or Firestore.
      throw ServerException('Failed to fetch external jobs: $e');
    }
  }

  JobModel _fromExternalJson(Map<String, dynamic> json) {
    return JobModel(
      id: 'ext_${json['id']}',
      title: json['title'] ?? json['job_title'] ?? 'Untitled role',
      companyId: 'external',
      companyName: json['company_name'] ?? json['company'] ?? 'Unknown company',
      companyLogo: json['company_logo'] ?? '',
      location: json['candidate_required_location'] ?? json['location'] ?? 'Not specified',
      isRemote: (json['candidate_required_location'] ?? '').toString().toLowerCase().contains('remote'),
      jobType: JobType.fullTime,
      experienceLevel: ExperienceLevel.mid,
      description: json['description'] ?? '',
      category: json['category'] ?? 'General',
      postedAt: DateTime.tryParse(json['publication_date']?.toString() ?? '') ?? DateTime.now(),
      isActive: true,
    );
  }
}
