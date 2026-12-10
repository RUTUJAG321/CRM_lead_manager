import 'dart:convert';
import 'dart:typed_data';
import 'package:crm_lead_manager/core/constants/storage_keys.dart';
import 'package:crm_lead_manager/core/error/app_exception.dart';
import 'package:crm_lead_manager/core/error/error_mapper.dart';
import 'package:crm_lead_manager/core/network/retry_interceptor.dart';
import 'package:crm_lead_manager/core/storage/cache_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      _handler(options);

  @override
  void close({bool force = false}) {}
}

void main() {
  group('ErrorMapper', () {
    test('passes through AppException unchanged', () {
      const err = InvalidCredentialsException();
      expect(ErrorMapper.map(err), same(err));
    });

    test('maps timeout and connection errors to NetworkException', () {
      final timeout = DioException(
        requestOptions: RequestOptions(path: '/leads'),
        type: DioExceptionType.connectionTimeout,
      );
      final connErr = DioException(
        requestOptions: RequestOptions(path: '/leads'),
        type: DioExceptionType.connectionError,
      );
      expect(ErrorMapper.map(timeout), isA<NetworkException>());
      expect(ErrorMapper.map(connErr), isA<NetworkException>());
    });

    test('maps HTTP status codes to typed AppExceptions', () {
      DioException buildBadResponse(int statusCode, [String? message]) {
        return DioException(
          requestOptions: RequestOptions(path: '/leads'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/leads'),
            statusCode: statusCode,
            data: message != null ? {'message': message} : null,
          ),
        );
      }

      expect(ErrorMapper.map(buildBadResponse(401)), isA<UnauthorizedException>());
      expect(ErrorMapper.map(buildBadResponse(404)), isA<NotFoundException>());
      expect(ErrorMapper.map(buildBadResponse(422, 'Bad field')),
          isA<ValidationException>());
      expect(ErrorMapper.map(buildBadResponse(503)), isA<ServerException>());
    });
  });

  group('RetryInterceptor', () {
    test('retries with exponential backoff and resolves on recovery', () async {
      var calls = 0;
      final recordedDelays = <Duration>[];

      final dio = Dio();
      dio.httpClientAdapter = _StubAdapter((options) async {
        calls++;
        if (calls < 3) {
          return ResponseBody.fromString(
            jsonEncode({'message': 'Temporary outage'}),
            503,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        return ResponseBody.fromString(
          jsonEncode({'ok': true}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      dio.interceptors.add(
        RetryInterceptor(
          dio: dio,
          maxRetries: 3,
          baseDelay: const Duration(milliseconds: 100),
          delayFn: (d) async => recordedDelays.add(d),
        ),
      );

      final response = await dio.get<Map<String, dynamic>>('/test');
      expect(response.data?['ok'], isTrue);
      expect(calls, 3);
      expect(recordedDelays, const [
        Duration(milliseconds: 100),
        Duration(milliseconds: 200),
      ]);
    });
  });

  group('CacheService', () {
    test('persists json and clears session caches without wiping theme', () async {
      SharedPreferences.setMockInitialValues({});
      final cache = CacheService();

      await cache.writeString(StorageKeys.themeMode, 'dark');
      await cache.writeJson(StorageKeys.leadsCache, [
        {'id': 'L-101'}
      ]);
      await cache.writeJson(StorageKeys.dashboardCache, {'total': 10});

      expect(await cache.readJson(StorageKeys.leadsCache), hasLength(1));

      await cache.clearSessionCaches();

      expect(await cache.readJson(StorageKeys.leadsCache), isNull);
      expect(await cache.readJson(StorageKeys.dashboardCache), isNull);
      expect(await cache.readString(StorageKeys.themeMode), 'dark');
    });
  });
}
