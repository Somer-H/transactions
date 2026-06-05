import '../../domain/entities/transaction.dart';

class TransactionModel extends Transaction {
  TransactionModel({
    super.id,
    required super.description,
    required super.amount,
    required super.date,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    double parsedAmount = (json['amount'] is num) ? (json['amount'] as num).toDouble() : double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0;
    if (json['type'] == 'EXPENSE') {
      parsedAmount = -parsedAmount.abs();
    }
    return TransactionModel(
      id: json['id'],
      description: json['description'] ?? '',
      amount: parsedAmount,
      date: json['date'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'description': description,
      'amount': amount,
      'date': date,
    };
  }
}
