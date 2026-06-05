import '../../../../core/network/http_client.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final HttpClient httpClient;

  TransactionRepositoryImpl({required this.httpClient});

  @override
  Future<List<Transaction>> getTransactions(int userId) async {
    final response = await httpClient.get('/transactions/user/$userId');

    if (response is List) {
      return response.map((json) => TransactionModel.fromJson(json)).toList();
    }
    return [];
  }

  @override
  Future<Transaction> getTransactionById(int id) async {
    final response = await httpClient.get('/transactions/$id');
    return TransactionModel.fromJson(response);
  }

  @override
  Future<Transaction> createTransaction(Transaction transaction, int userId, int categoryId) async {

    
    final body = {
      'userId': userId,
      'type': transaction.amount < 0 ? 'EXPENSE' : 'INCOME',
      'amount': transaction.amount.abs(),
      'title': transaction.description,
      'categoryId': categoryId,
      'date': '${transaction.date}T00:00:00',
    };

    final response = await httpClient.post('/transactions', body: body);
    if (response is Map<String, dynamic>) {
      return TransactionModel(
        id: response['id'],
        description: response['title'] ?? '',
        amount: response['type'] == 'EXPENSE'
            ? -(response['amount'] ?? 0.0)
            : (response['amount'] ?? 0.0),
        date: (response['date'] as String).split('T').first,
      );
    }
    throw ServerFailure('Invalid response on create transaction');
  }

  @override
  Future<Transaction> updateTransaction(int id, Transaction transaction, int userId, int categoryId) async {
    final body = {
      'userId': userId,
      'type': transaction.amount < 0 ? 'EXPENSE' : 'INCOME',
      'amount': transaction.amount.abs(),
      'title': transaction.description,
      'categoryId': categoryId,
      'date': '${transaction.date}T00:00:00',
    };

    final response = await httpClient.put('/transactions/$id', body: body);
    if (response is Map<String, dynamic>) {
      return TransactionModel(
        id: response['id'],
        description: response['title'] ?? '',
        amount: response['type'] == 'EXPENSE'
            ? -(response['amount'] ?? 0.0)
            : (response['amount'] ?? 0.0),
        date: (response['date'] as String).split('T').first,
      );
    }
    throw ServerFailure('Invalid response on update transaction');
  }

  @override
  Future<void> deleteTransaction(int id) async {
    await httpClient.delete('/transactions/$id');
  }
}
