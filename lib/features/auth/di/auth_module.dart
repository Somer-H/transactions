import '../../../core/network/http_client.dart';
import '../../../core/local_storage/secure_storage.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../domain/repositories/auth_repository.dart';

class AuthModule {
  late final AuthRepository authRepository;

  AuthModule({required HttpClient httpClient}) {
    _initDependencies(httpClient);
  }

  void _initDependencies(HttpClient httpClient) {
    final secureStorage = SecureStorage();
    authRepository = AuthRepositoryImpl(
      httpClient: httpClient,
      secureStorage: secureStorage,
    );
  }
}
