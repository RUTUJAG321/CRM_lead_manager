import '../../auth/domain/user.dart';

abstract class ProfileRepository {
  Future<User> updateProfile({required String name, required String phone});
}
