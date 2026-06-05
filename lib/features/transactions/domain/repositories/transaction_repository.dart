import '../entities/transaction.dart';

abstract class TransactionRepository {
  Future<List<Transaction>> getTransactions(int userId);
  Future<Transaction> getTransactionById(int id);
  Future<Transaction> createTransaction(Transaction transaction, int userId, int categoryId);
  Future<Transaction> updateTransaction(int id, Transaction transaction, int userId, int categoryId);
  Future<void> deleteTransaction(int id);
}
