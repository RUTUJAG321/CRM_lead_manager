import 'package:crm_lead_manager/core/constants/storage_keys.dart';
import 'package:crm_lead_manager/core/error/app_exception.dart';
import 'package:crm_lead_manager/core/storage/cache_service.dart';
import 'package:crm_lead_manager/core/storage/secure_storage_service.dart';
import 'package:crm_lead_manager/features/auth/data/auth_repository_impl.dart';
import 'package:crm_lead_manager/features/auth/data/mock_auth_datasource.dart';
import 'package:crm_lead_manager/features/auth/domain/auth_repository.dart';
import 'package:crm_lead_manager/features/auth/domain/user.dart';
import 'package:crm_lead_manager/features/auth/presentation/auth_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockSecureStorageService extends Mock implements SecureStorageService {}

void main() {
  const testUser = User(
    id: 'u1',
    name: 'Rutuja Patil',
    email: 'admin@crm.com',
    phone: '+919876543210',
    role: 'Sales Manager',
  );

  group('AuthController', () {
    late MockAuthRepository repo;

    setUp(() {
      repo = MockAuthRepository();
    });

    ProviderContainer createContainer() {
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('restores null session when no stored token exists', () async {
      when(() => repo.restoreSession()).thenAnswer((_) async => null);
      final container = createContainer();

      final state = await container.read(authControllerProvider.future);
      expect(state.isAuthenticated, isFalse);
      expect(state.user, isNull);
    });

    test('restores authenticated user when token exists', () async {
      when(() => repo.restoreSession()).thenAnswer((_) async => testUser);
      final container = createContainer();

      final state = await container.read(authControllerProvider.future);
      expect(state.isAuthenticated, isTrue);
      expect(state.user, testUser);
    });

    test('login updates state on success and rethrows on invalid credentials',
        () async {
      when(() => repo.restoreSession()).thenAnswer((_) async => null);
      when(() => repo.login('admin@crm.com', 'Admin@123'))
          .thenAnswer((_) async => testUser);
      when(() => repo.login('bad@crm.com', 'wrong'))
          .thenThrow(const InvalidCredentialsException());

      final container = createContainer();
      await container.read(authControllerProvider.future);

      await expectLater(
        () => container
            .read(authControllerProvider.notifier)
            .login('bad@crm.com', 'wrong'),
        throwsA(isA<InvalidCredentialsException>()),
      );

      await container
          .read(authControllerProvider.notifier)
          .login('admin@crm.com', 'Admin@123');

      final state = container.read(authControllerProvider).valueOrNull;
      expect(state?.isAuthenticated, isTrue);
      expect(state?.user, testUser);
    });

    test('updateProfile and logout update auth state', () async {
      when(() => repo.restoreSession()).thenAnswer((_) async => testUser);
      when(() => repo.updateProfile(name: 'Rutuja S', phone: '+919999988888'))
          .thenAnswer(
        (_) async => testUser.copyWith(
          name: 'Rutuja S',
          phone: '+919999988888',
        ),
      );
      when(() => repo.logout()).thenAnswer((_) async {});

      final container = createContainer();
      await container.read(authControllerProvider.future);

      await container
          .read(authControllerProvider.notifier)
          .updateProfile('Rutuja S', '+919999988888');

      expect(
        container.read(authControllerProvider).valueOrNull?.user?.name,
        'Rutuja S',
      );

      await container.read(authControllerProvider.notifier).logout();
      expect(
        container.read(authControllerProvider).valueOrNull?.isAuthenticated,
        isFalse,
      );
      verify(() => repo.logout()).called(1);
    });
  });

  group('AuthRepositoryImpl', () {
    test('login persists token & user, logout clears secure storage and cache',
        () async {
      SharedPreferences.setMockInitialValues({});
      final secure = MockSecureStorageService();
      final cache = CacheService();
      final store = <String, String>{};

      when(() => secure.write(any(), any())).thenAnswer((inv) async {
        store[inv.positionalArguments[0] as String] =
            inv.positionalArguments[1] as String;
      });
      when(() => secure.read(any())).thenAnswer(
        (inv) async => store[inv.positionalArguments[0] as String],
      );
      when(() => secure.clearAll()).thenAnswer((_) async => store.clear());

      final repo = AuthRepositoryImpl(MockAuthDataSource(), secure, cache);
      final user = await repo.login('admin@crm.com', 'Admin@123');
      expect(user.email, 'admin@crm.com');
      expect(store[StorageKeys.authToken], isNotEmpty);

      final restored = await repo.restoreSession();
      expect(restored?.email, 'admin@crm.com');

      await cache.writeJson(StorageKeys.leadsCache, [
        {'id': 'L-101'}
      ]);
      await repo.logout();

      expect(store, isEmpty);
      expect(await cache.readJson(StorageKeys.leadsCache), isNull);
    });
  });
}
