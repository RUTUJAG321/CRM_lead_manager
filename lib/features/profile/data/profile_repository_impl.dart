import '../../../core/constants/storage_keys.dart';
import '../../../core/storage/cache_service.dart';
import '../../auth/data/user_model.dart';
import '../../auth/domain/auth_repository.dart';
import '../../auth/domain/user.dart';
import '../domain/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._authRepository, this._cache);

  final AuthRepository _authRepository;
  final CacheService _cache;

  @override
  Future<User> updateProfile({
    required String name,
    required String phone,
  }) async {
    final updated = await _authRepository.updateProfile(
      name: name,
      phone: phone,
    );
    await _cache.writeJson(
      StorageKeys.userJson,
      UserModel.fromUser(updated).toJson(),
    );
    return updated;
  }
}
