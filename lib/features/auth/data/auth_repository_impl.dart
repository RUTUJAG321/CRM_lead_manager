import 'dart:convert';
import '../../../core/constants/storage_keys.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/storage/cache_service.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../domain/auth_repository.dart';
import '../domain/user.dart';
import 'mock_auth_datasource.dart';
import 'user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._storage, this._cache);

  final MockAuthDataSource _remote;
  final SecureStorageService _storage;
  final CacheService _cache;

  @override
  Future<User> login(String email, String password) async {
    try {
      final result = await _remote.login(email, password);
      await _storage.write(StorageKeys.authToken, result.token);
      await _storage.write(
        StorageKeys.userJson,
        jsonEncode(result.user.toJson()),
      );
      return result.user;
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  @override
  Future<User?> restoreSession() async {
    try {
      final token = await _storage.read(StorageKeys.authToken);
      final json = await _storage.read(StorageKeys.userJson);
      if (token == null || token.isEmpty || json == null || json.isEmpty) {
        return null;
      }
      return UserModel.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<User> updateProfile({
    required String name,
    required String phone,
  }) async {
    try {
      final json = await _storage.read(StorageKeys.userJson);
      if (json == null) {
        throw const UnauthorizedException();
      }
      final current = UserModel.fromJson(
        jsonDecode(json) as Map<String, dynamic>,
      );
      final updated = await _remote.updateProfile(current, name, phone);
      await _storage.write(
        StorageKeys.userJson,
        jsonEncode(updated.toJson()),
      );
      return updated;
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  @override
  Future<void> logout() async {
    await Future.wait([
      _storage.clearAll(),
      _cache.clearSessionCaches(),
    ]);
  }
}
