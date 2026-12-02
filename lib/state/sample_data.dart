import '../models/expense.dart';
import '../models/transfer.dart';

List<Expense> sampleExpenses() => [
      Expense(name: 'أحمد محمود', amount: 1500, date: DateTime(2026, 11, 28)),
      Expense(name: 'محمد علي', amount: 2300, date: DateTime(2026, 11, 25)),
      Expense(name: 'خالد إبراهيم', amount: 950, date: DateTime(2026, 11, 22)),
      Expense(name: 'سعيد حسن', amount: 1750, date: DateTime(2026, 11, 18)),
      Expense(name: 'يوسف عمر', amount: 3200, date: DateTime(2026, 11, 12)),
    ];

List<Transfer> sampleTransfers() => [
      Transfer(operationNumber: '1048', bank: 'البنك الأهلي', amount: 5000, date: DateTime(2026, 11, 27)),
      Transfer(operationNumber: '1047', bank: 'بنك مصر', amount: 3500, date: DateTime(2026, 11, 20)),
      Transfer(operationNumber: '1046', bank: 'بنك القاهرة', amount: 2000, date: DateTime(2026, 11, 14)),
      Transfer(operationNumber: '1045', bank: 'البنك الأهلي', amount: 4200, date: DateTime(2026, 11, 5)),
    ];
