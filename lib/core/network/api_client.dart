import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../constants/app_constants.dart';

/// Thin wrapper around [Dio] used for all REST API calls (job feeds,
/// external job-board aggregation, geocoding, etc). Firebase SDKs are used
/// directly for auth/Firestore/storage, while this client is reserved for
/// plain REST endpoints.
class ApiClient {
  late final Dio dio;

  ApiClient({String? authToken}) {
    dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseApiUrl,
        connectTimeout: AppConstants.apiConnectTimeout,
        receiveTimeout: AppConstants.apiReceiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          if (authToken != null) 'Authorization': 'Bearer $authToken',
        },
      ),
    );

    dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: false,
        requestBody: true,
        responseBody: true,
        compact: true,
      ),
    );
  }

  void updateAuthToken(String? token) {
    if (token == null) {
      dio.options.headers.remove('Authorization');
    } else {
      dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  Future<Response> get(String path, {Map<String, dynamic>? query}) =>
      dio.get(path, queryParameters: query);

  Future<Response> post(String path, {dynamic data}) => dio.post(path, data: data);

  Future<Response> put(String path, {dynamic data}) => dio.put(path, data: data);

  Future<Response> delete(String path) => dio.delete(path);
}
