import '../entities/user.dart';

abstract class AuthRepository {
  Future<User> login(String username, String password);
  Future<User> register(User user, String password);
  Future<User?> checkAuth();
  Future<void> logout();
}
