class Transfer {
  const Transfer({
    required this.operationNumber,
    required this.bank,
    required this.amount,
    required this.date,
  });

  final String operationNumber;
  final String bank;
  final double amount;
  final DateTime date;
}
