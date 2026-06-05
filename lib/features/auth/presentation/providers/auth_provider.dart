import 'package:flutter/material.dart';
import '../../../../core/network/http_client.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/error/failures.dart';

enum AuthStatus { initial, loading, success, error, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final AuthRepository authRepository;
  final HttpClient httpClient;

  AuthProvider({required this.authRepository, required this.httpClient});

  User? _currentUser;
  AuthStatus _status = AuthStatus.initial;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  AuthStatus get status => _status;
  String? get errorMessage => _errorMessage;

  Future<void> checkAuthStatus() async {
    _status = AuthStatus.loading;
    notifyListeners();

    try {
      final user = await authRepository.checkAuth();
      if (user != null) {
        _currentUser = user;
        if (user.token != null) {
          httpClient.setToken(user.token!);
        }
        _status = AuthStatus.success;
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (e) {
      _status = AuthStatus.unauthenticated;
    } finally {
      notifyListeners();
    }
  }

  Future<void> login(String username, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await authRepository.login(username, password);
      _currentUser = user;
      if (user.token != null) {
        httpClient.setToken(user.token!);
      }
      _status = AuthStatus.success;
    } on Failure catch (e) {
      _errorMessage = e.message;
      _status = AuthStatus.error;
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> register(String username, String password, String name, String lastName) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = User(username: username, name: name, lastName: lastName);
      await authRepository.register(user, password);
      _status = AuthStatus.success;
    } on Failure catch (e) {
      _errorMessage = e.message;
      _status = AuthStatus.error;
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await authRepository.logout();
    _currentUser = null;
    httpClient.clearToken();
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void clearError() {
    if (_status == AuthStatus.error) {
      _status = AuthStatus.unauthenticated;
      _errorMessage = null;
      notifyListeners();
    }
  }
}
