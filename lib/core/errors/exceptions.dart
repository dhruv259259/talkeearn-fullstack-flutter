class AppException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  const AppException({
    required this.message,
    this.statusCode,
    this.data,
  });

  @override
  String toString() =>
      'AppException(message: $message, statusCode: $statusCode)';
}

class NetworkException extends AppException {
  const NetworkException({super.message = 'No internet connection.'});
}

class ServerException extends AppException {
  const ServerException({required super.message, super.statusCode, super.data});
}

class UnauthorizedException extends AppException {
  const UnauthorizedException({super.message = 'Unauthorized.'});
}

class TimeoutException extends AppException {
  const TimeoutException({super.message = 'Request timed out.'});
}

class CacheException extends AppException {
  const CacheException({super.message = 'Cache read/write failed.'});
}
