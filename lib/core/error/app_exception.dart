sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection. Please try again.']);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Session expired. Please log in again.']);
}

class InvalidCredentialsException extends AppException {
  const InvalidCredentialsException([super.message = 'Invalid email or password.']);
}

class ServerException extends AppException {
  const ServerException([super.message = 'Server error. Please try again later.']);
}

class ValidationException extends AppException {
  const ValidationException(super.message);
}

class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Item not found.']);
}

class UnknownException extends AppException {
  const UnknownException([super.message = 'Something went wrong.']);
}s