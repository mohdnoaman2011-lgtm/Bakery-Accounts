class Expense {
  const Expense({
    required this.name,
    required this.amount,
    required this.date,
  });

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        name: json['name'] as String,
        amount: (json['amount'] as num).toDouble(),
        date: DateTime.parse(json['date'] as String),
      );

  final String name;
  final double amount;
  final DateTime date;

  Map<String, dynamic> toJson() => {
        'name': name,
        'amount': amount,
        'date': date.toIso8601String(),
      };
}
