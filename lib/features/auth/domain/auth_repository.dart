import 'user.dart';

abstract class AuthRepository {
  Future<User> login(String email, String password);
  Future<User?> restoreSession();
  Future<User> updateProfile({required String name, required String phone});
  Future<void> logout();
}
