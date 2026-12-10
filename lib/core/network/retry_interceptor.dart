import 'dart:async';
import 'package:dio/dio.dart';

typedef DelayCallback = Future<void> Function(Duration duration);

/// Retries transient network and 5xx errors using exponential backoff.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required Dio dio,
    this.maxRetries = 3,
    this.baseDelay = const Duration(milliseconds: 400),
    DelayCallback? delayFn,
  })  : _dio = dio,
        _delayFn = delayFn ?? Future<void>.delayed;

  static const _retryCountKey = 'retry_attempt';

  final Dio _dio;
  final int maxRetries;
  final Duration baseDelay;
  final DelayCallback _delayFn;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final attempt = (err.requestOptions.extra[_retryCountKey] as int?) ?? 0;

    if (!_shouldRetry(err) || attempt >= maxRetries) {
      return handler.next(err);
    }

    // Exponential backoff: baseDelay * 2^attempt (e.g. 400ms, 800ms, 1600ms)
    final delay = baseDelay * (1 << attempt);
    await _delayFn(delay);

    final nextOptions = err.requestOptions;
    nextOptions.extra[_retryCountKey] = attempt + 1;

    try {
      final response = await _dio.fetch<dynamic>(nextOptions);
      return handler.resolve(response);
    } on DioException catch (retryErr) {
      return handler.next(retryErr);
    }
  }

  bool _shouldRetry(DioException err) {
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError) {
      return true;
    }

    final statusCode = err.response?.statusCode;
    return statusCode != null && statusCode >= 500;
  }
}
