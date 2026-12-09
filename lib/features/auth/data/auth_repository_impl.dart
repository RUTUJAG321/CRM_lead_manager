import 'dart:convert';
import '../../../core/constants/storage_keys.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../domain/auth_repository.dart';
import '../domain/user.dart';
import 'mock_auth_datasource.dart';
import 'user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._storage);

  final MockAuthDataSource _remote;
  final SecureStorageService _storage;

  @override
  Future<User> login(String email, String password) async {
    final result = await _remote.login(email, password);
    await _storage.write(StorageKeys.authToken, result.token);
    await _storage.write(StorageKeys.userJson, jsonEncode(result.user.toJson()));
    return result.user;
  }

  @override
  Future<User?> restoreSession() async {
    final token = await _storage.read(StorageKeys.authToken);
    final json = await _storage.read(StorageKeys.userJson);
    if (token == null || json == null) return null;
    return UserModel.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  @override
  Future<User> updateProfile(
      {required String name, required String phone}) async {
    final json = await _storage.read(StorageKeys.userJson);
    final current = UserModel.fromJson(jsonDecode(json!) as Map<String, dynamic>);
    final updated = await _remote.updateProfile(current, name, phone);
    await _storage.write(StorageKeys.userJson, jsonEncode(updated.toJson()));
    return updated;
  }

  @override
  Future<void> logout() => _storage.clearAll();
}