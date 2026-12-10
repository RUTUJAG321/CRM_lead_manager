import 'dart:io';
import 'package:dio/dio.dart';
import 'app_exception.dart';

class ErrorMapper {
  ErrorMapper._();

  static AppException map(Object error) {
    if (error is AppException) return error;

    if (error is DioException) {
      if (error.error is AppException) {
        return error.error as AppException;
      }

      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.transformTimeout:
          return const NetworkException(
            'Request timed out. Please check your connection and try again.',
          );
        case DioExceptionType.connectionError:
          return const NetworkException();
        case DioExceptionType.badResponse:
          return _mapStatusCode(
            error.response?.statusCode,
            _extractMessage(error.response?.data),
          );
        case DioExceptionType.cancel:
          return const UnknownException('Request was cancelled.');
        case DioExceptionType.badCertificate:
          return const NetworkException('Secure connection verification failed.');
        case DioExceptionType.unknown:
          if (error.error is SocketException) {
            return const NetworkException();
          }
          return const UnknownException();
      }
    }

    if (error is SocketException) {
      return const NetworkException();
    }

    if (error is FormatException) {
      return const ServerException('Unexpected data format from server.');
    }

    return const UnknownException();
  }

  static AppException _mapStatusCode(int? statusCode, String? serverMessage) {
    return switch (statusCode) {
      400 => ValidationException(
          serverMessage ?? 'Invalid request. Please check your input.',
        ),
      401 => UnauthorizedException(
          serverMessage ?? 'Session expired. Please log in again.',
        ),
      403 => UnauthorizedException(
          serverMessage ?? 'You do not have permission to perform this action.',
        ),
      404 => NotFoundException(serverMessage ?? 'Requested resource not found.'),
      422 => ValidationException(
          serverMessage ?? 'Validation failed. Please review your fields.',
        ),
      final code when code != null && code >= 500 => ServerException(
          serverMessage ?? 'Server error ($code). Please try again later.',
        ),
      _ => UnknownException(serverMessage ?? 'Something went wrong.'),
    };
  }

  static String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final msg = data['message'] ?? data['error'];
      if (msg is String && msg.trim().isNotEmpty) return msg.trim();
    }
    return null;
  }
}
