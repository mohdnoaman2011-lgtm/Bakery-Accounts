class Expense {
  const Expense({
    required this.name,
    required this.amount,
    required this.date,
  });

  final String name;
  final double amount;
  final DateTime date;
}
