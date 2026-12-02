class Transfer {
  const Transfer({
    required this.operationNumber,
    required this.bank,
    required this.amount,
    required this.date,
  });

  factory Transfer.fromJson(Map<String, dynamic> json) => Transfer(
        operationNumber: json['operationNumber'] as String,
        bank: json['bank'] as String,
        amount: (json['amount'] as num).toDouble(),
        date: DateTime.parse(json['date'] as String),
      );

  final String operationNumber;
  final String bank;
  final double amount;
  final DateTime date;

  Map<String, dynamic> toJson() => {
        'operationNumber': operationNumber,
        'bank': bank,
        'amount': amount,
        'date': date.toIso8601String(),
      };
}
