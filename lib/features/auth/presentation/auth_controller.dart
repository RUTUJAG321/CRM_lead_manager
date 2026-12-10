import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/storage/cache_service.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../data/auth_repository_impl.dart';
import '../data/mock_auth_datasource.dart';
import '../domain/auth_repository.dart';
import 'auth_state.dart';

final authDataSourceProvider = Provider<MockAuthDataSource>(
  (ref) => MockAuthDataSource(),
);

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.watch(authDataSourceProvider),
    ref.watch(secureStorageProvider),
    ref.watch(cacheServiceProvider),
  );
});

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthState>(AuthController.new);

class AuthController extends AsyncNotifier<AuthState> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  /// Runs on app start: auto-restores secure token/user session.
  @override
  Future<AuthState> build() async {
    final user = await _repo.restoreSession();
    return AuthState(user: user);
  }

  /// Throws AppException on failure so the login screen can show the message.
  Future<void> login(String email, String password) async {
    final user = await _repo.login(email, password);
    state = AsyncData(AuthState(user: user));
  }

  Future<void> updateProfile(String name, String phone) async {
    final user = await _repo.updateProfile(name: name, phone: phone);
    state = AsyncData(AuthState(user: user));
  }

  Future<void> logout() async {
    await _repo.logout();
    state = const AsyncData(AuthState());
  }
}
