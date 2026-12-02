import 'package:flutter/foundation.dart';

import '../models/expense.dart';
import '../models/transfer.dart';

class AppController extends ChangeNotifier {
  AppController({
    List<Expense> expenses = const [],
    List<Transfer> transfers = const [],
  })  : _expenses = [...expenses],
        _transfers = [...transfers];

  final List<Expense> _expenses;
  final List<Transfer> _transfers;

  List<Expense> get expenses => List.unmodifiable(_expenses);
  List<Transfer> get transfers => List.unmodifiable(_transfers);

  /// أسماء المستفيدين بدون تكرار، بترتيب أول ظهور.
  List<String> get beneficiaries => {for (final e in _expenses) e.name}.toList();

  double get totalExpenses => _expenses.fold(0, (sum, e) => sum + e.amount);

  double get totalTransfers => _transfers.fold(0, (sum, t) => sum + t.amount);

  /// الإجمالي = إجمالي المنصرف + إجمالي التحويلات.
  double get grandTotal => totalExpenses + totalTransfers;

  void addExpense(Expense expense) {
    _expenses.insert(0, expense);
    notifyListeners();
  }

  void addTransfer(Transfer transfer) {
    _transfers.insert(0, transfer);
    notifyListeners();
  }
}
