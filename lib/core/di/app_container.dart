import '../network/http_client.dart';
import '../../features/auth/di/auth_module.dart';
import '../../features/transactions/di/transaction_module.dart';
import '../../features/categories/di/category_module.dart';

class AppContainer {
  late final HttpClient httpClient;
  late final AuthModule authModule;
  late final TransactionModule transactionModule;
  late final CategoryModule categoryModule;

  AppContainer() {
    httpClient = HttpClient();
    authModule = AuthModule(httpClient: httpClient);
    transactionModule = TransactionModule(httpClient: httpClient);
    categoryModule = CategoryModule(httpClient: httpClient);
  }
}
