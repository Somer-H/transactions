import 'package:flutter/material.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';

enum TransactionStatus { initial, loading, success, error }

class TransactionProvider extends ChangeNotifier {
  final TransactionRepository repository;

  TransactionProvider({required this.repository});

  List<Transaction> _transactions = [];
  TransactionStatus _status = TransactionStatus.initial;
  String? _errorMessage;

  List<Transaction> get transactions => _transactions;
  TransactionStatus get status => _status;
  String? get errorMessage => _errorMessage;

  Future<void> fetchTransactions(int userId) async {
    _status = TransactionStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _transactions = await repository.getTransactions(userId);
      _status = TransactionStatus.success;
    } on Failure catch (e) {
      _errorMessage = e.message;
      _status = TransactionStatus.error;
    } catch (e) {
      _errorMessage = e.toString();
      _status = TransactionStatus.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> saveTransaction({
    int? id,
    required int userId,
    required int categoryId,
    required String description,
    required String amountText,
    required String date,
  }) async {
    _status = TransactionStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final cleanAmount = amountText.replaceAll(RegExp(r'[^\d.\-]'), '');
      final amount = double.tryParse(cleanAmount) ?? 0.0;
      final tx = Transaction(id: id, description: description, amount: amount, date: date);

      if (id != null) {
        final updatedTx = await repository.updateTransaction(id, tx, userId, categoryId);
        final index = _transactions.indexWhere((t) => t.id == id);
        if (index != -1) {
          _transactions[index] = updatedTx;
        }
      } else {
        final newTx = await repository.createTransaction(tx, userId, categoryId);
        _transactions.add(newTx);
      }
      _status = TransactionStatus.success;
    } on Failure catch (e) {
      _errorMessage = e.message;
      _status = TransactionStatus.error;
    } catch (e) {
      _errorMessage = e.toString();
      _status = TransactionStatus.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> deleteTransaction(int id) async {
    _status = TransactionStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.deleteTransaction(id);
      _transactions.removeWhere((t) => t.id == id);
      _status = TransactionStatus.success;
    } on Failure catch (e) {
      _errorMessage = e.message;
      _status = TransactionStatus.error;
    } catch (e) {
      _errorMessage = e.toString();
      _status = TransactionStatus.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> validateAndSaveTransaction({
    int? id,
    required int? userId,
    required int? categoryId,
    required String description,
    required String amountText,
    required String date,
  }) async {
    if (userId == null || categoryId == null) {
      _errorMessage = 'Error: Datos incompletos. Selecciona una categoría.';
      _status = TransactionStatus.error;
      notifyListeners();
      return;
    }

    await saveTransaction(
      id: id,
      userId: userId,
      categoryId: categoryId,
      description: description,
      amountText: amountText,
      date: date,
    );
  }

  Future<void> validateAndDeleteTransaction(int? transactionId) async {
    if (transactionId == null) return;
    await deleteTransaction(transactionId);
  }
}
