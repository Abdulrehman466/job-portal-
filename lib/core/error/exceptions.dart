/// Low-level exceptions thrown by data sources (remote/local).
/// Repositories catch these and convert them into [Failure]s.
class ServerException implements Exception {
  final String message;
  ServerException([this.message = 'Server error']);
}

class CacheException implements Exception {
  final String message;
  CacheException([this.message = 'Cache error']);
}

class AuthException implements Exception {
  final String message;
  AuthException([this.message = 'Auth error']);
}

class NetworkException implements Exception {
  final String message;
  NetworkException([this.message = 'No internet connection']);
}

class StorageException implements Exception {
  final String message;
  StorageException([this.message = 'Storage error']);
}
