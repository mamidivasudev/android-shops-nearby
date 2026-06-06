class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, {this.statusCode});

  @override
  String toString() => 'AppException: $message (code: $statusCode)';
}

class ServerException extends AppException {
  const ServerException(super.message, {super.statusCode});
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection.']);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Session expired. Please login again.']) : super(statusCode: 401);
}

class ForbiddenException extends AppException {
  const ForbiddenException([super.message = 'Access denied.']) : super(statusCode: 403);
}

class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Resource not found.']) : super(statusCode: 404);
}

class CacheException extends AppException {
  const CacheException([super.message = 'Local storage error.']);
}
