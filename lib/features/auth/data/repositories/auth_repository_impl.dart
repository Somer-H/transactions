import 'dart:convert';
import '../../../../core/network/http_client.dart';
import '../../../../core/local_storage/secure_storage.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final HttpClient httpClient;
  final SecureStorage secureStorage;

  AuthRepositoryImpl({required this.httpClient, required this.secureStorage});

  @override
  Future<User> login(String username, String password) async {
    final body = {'username': username, 'password': password};
    final response = await httpClient.post('/users/login', body: body);

    if (response is Map<String, dynamic>) {
      final token = response['token'] as String?;
      final message = response['message'] as String?;
      if (token == null) {
        throw ServerFailure(message ?? 'Token no recibido');
      }

      int? userId;
      String? sub;
      try {
        final parts = token.split('.');
        if (parts.length == 3) {
          final payload = parts[1];
          var normalized = base64Url.normalize(payload);
          var resp = utf8.decode(base64Url.decode(normalized));
          final payloadMap = json.decode(resp);
          userId = payloadMap['userId'];
          sub = payloadMap['sub'];
        }
      } catch (_) {}

      await secureStorage.saveToken(token);

      final responseName = response['name'] as String?;
      final responseLastName = response['lastName'] as String?;

      return UserModel(
        id: userId,
        username: sub ?? username,
        name: responseName ?? username,
        lastName: responseLastName ?? '',
        token: token,
      );
    }

    throw ServerFailure('Respuesta inválida del servidor');
  }

  @override
  Future<User> register(User user, String password) async {
    final body = {
      'name': user.name,
      'lastName': user.lastName,
      'username': user.username,
      'password': password,
    };

    final response = await httpClient.post('/users/register', body: body);

    if (response is Map<String, dynamic>) {
      return UserModel(
        id: response['id'],
        username: response['username'] ?? user.username,
        name: response['name'] ?? user.name,
        lastName: response['lastName'] ?? user.lastName,
        token: null,
      );
    }
    throw ServerFailure('Respuesta inválida del servidor en registro');
  }

  @override
  Future<User?> checkAuth() async {
    final token = await secureStorage.getToken();
    if (token == null) return null;

    int? userId;
    try {
      final parts = token.split('.');
      if (parts.length == 3) {
        final payload = parts[1];
        var normalized = base64Url.normalize(payload);
        var resp = utf8.decode(base64Url.decode(normalized));
        final payloadMap = json.decode(resp);

        if (payloadMap.containsKey('exp')) {
          final exp = payloadMap['exp'] * 1000;
          final now = DateTime.now().millisecondsSinceEpoch;
          if (now > exp) {
            await logout();
            return null;
          }
        }
        userId = payloadMap['userId'];
        final username = payloadMap['sub'] ?? '';

        // JWT only has sub/userId - use sub (username) as the display name
        return UserModel(
          id: userId,
          username: username,
          name: username,
          lastName: '',
          token: token,
        );
      }
    } catch (e) {
      await logout();
    }
    return null;
  }

  @override
  Future<void> logout() async {
    await secureStorage.deleteToken();
  }
}
