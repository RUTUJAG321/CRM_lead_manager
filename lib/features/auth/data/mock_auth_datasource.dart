import '../../../core/error/app_exception.dart';
import 'user_model.dart';

class MockAuthDataSource {
  static const _validEmail = 'admin@crm.com';
  static const _validPassword = 'Admin@123';

  Future<({String token, UserModel user})> login(
      String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 1500));

    if (email.trim().toLowerCase() != _validEmail ||
        password != _validPassword) {
      throw const InvalidCredentialsException();
    }

    return (
      token: 'mock_jwt_${DateTime.now().millisecondsSinceEpoch}',
      user: const UserModel(
        id: 'u1',
        name: 'Rutuja Patil',
        email: _validEmail,
        phone: '+919876543210',
        role: 'Sales Manager',
      ),
    );
  }

  Future<UserModel> updateProfile(
      UserModel current, String name, String phone) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return UserModel.fromUser(current.copyWith(name: name, phone: phone));
  }
}