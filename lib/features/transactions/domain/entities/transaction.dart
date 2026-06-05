class Transaction {
  final int? id;
  final String description;
  final double amount;
  final String date;

  Transaction({
    this.id,
    required this.description,
    required this.amount,
    required this.date,
  });
}
