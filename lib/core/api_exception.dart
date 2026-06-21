/// Custom exception classes for API error handling.

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  ApiException(this.message, {this.statusCode, this.errors});

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class UnauthorizedException extends ApiException {
  UnauthorizedException([String message = 'Session expired. Please log in again.'])
      : super(message, statusCode: 401);
}

class ForbiddenException extends ApiException {
  ForbiddenException([String message = 'Access denied.'])
      : super(message, statusCode: 403);
}

class ValidationException extends ApiException {
  ValidationException(String message, {Map<String, dynamic>? errors})
      : super(message, statusCode: 400, errors: errors);
}

class NetworkException extends ApiException {
  NetworkException([String message = 'Network error. Please check your connection.'])
      : super(message, statusCode: null);
}

class ServerException extends ApiException {
  ServerException([String message = 'Server error. Please try again later.'])
      : super(message, statusCode: 500);
}
