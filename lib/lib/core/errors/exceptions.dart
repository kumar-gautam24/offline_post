// lib/core/errors/exceptions.dart

/// Thrown when a remote server request fails.
class ServerException implements Exception {
  final String message;
  const ServerException([this.message = 'An unexpected server error occurred']);

  @override
  String toString() => 'ServerException: $message';
}

/// Thrown when a local cache operation fails.
class CacheException implements Exception {
  final String message;
  const CacheException([this.message = 'A cache error occurred']);

  @override
  String toString() => 'CacheException: $message';
}

/// Thrown when there is no network connectivity.
class NetworkException implements Exception {
  final String message;
  const NetworkException([this.message = 'No internet connection']);

  @override
  String toString() => 'NetworkException: $message';
}
