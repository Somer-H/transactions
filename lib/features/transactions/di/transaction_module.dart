import '../../../core/network/http_client.dart';
import '../data/repositories/transaction_repository_impl.dart';
import '../domain/repositories/transaction_repository.dart';

class TransactionModule {
  late final TransactionRepository transactionRepository;

  TransactionModule({required HttpClient httpClient}) {
    _initDependencies(httpClient);
  }

  void _initDependencies(HttpClient httpClient) {
    transactionRepository = TransactionRepositoryImpl(httpClient: httpClient);
  }
}
