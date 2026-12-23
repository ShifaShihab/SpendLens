class Expense {
  final String id;
  final String merchant;
  final double amount;
  final String category;
  final DateTime date;

  Expense({
    required this.id,
    required this.merchant,
    required this.amount,
    required this.category,
    required this.date,
  });

  // Convert Expense object to a Map so Hive can save it locally
  Map<String, dynamic> toMap() => {
    'id': id,
    'merchant': merchant,
    'amount': amount,
    'category': category,
    'date': date.toIso8601String(),
  };

  // Convert saved Map back into an Expense object
  factory Expense.fromMap(Map<dynamic, dynamic> map) => Expense(
    id: map['id'] as String,
    merchant: map['merchant'] as String,
    amount: (map['amount'] as num).toDouble(),
    category: map['category'] as String,
    date: DateTime.parse(map['date'] as String),
  );
}