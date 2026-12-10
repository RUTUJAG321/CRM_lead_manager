import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/storage/cache_service.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/profile_repository_impl.dart';
import '../domain/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepositoryImpl(
    ref.watch(authRepositoryProvider),
    ref.watch(cacheServiceProvider),
  );
});

final profileControllerProvider =
    NotifierProvider<ProfileController, bool>(ProfileController.new);

class ProfileController extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> updateProfile({
    required String name,
    required String phone,
  }) async {
    state = true;
    try {
      await ref
          .read(authControllerProvider.notifier)
          .updateProfile(name.trim(), phone.trim());
    } finally {
      state = false;
    }
  }
}
