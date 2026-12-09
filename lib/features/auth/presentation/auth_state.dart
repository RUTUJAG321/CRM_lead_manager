import '../domain/user.dart';

class AuthState {
  const AuthState({this.user});
  final User? user;
  bool get isAuthenticated => user != null;
}