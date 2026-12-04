import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/beneficiary.dart';
import '../models/expense.dart';
import '../models/transfer.dart';

const defaultAppName = 'إدارة حسابات الأفران';
const defaultCurrency = 'ج.س';

/// حالة التطبيق + الحفظ التلقائي على الجهاز بعد كل تغيير.
class AppController extends ChangeNotifier {
  AppController({this.persist});

  static const _storageKey = 'bakery_data_v1';

  /// دالة الحفظ (null في الاختبارات).
  final Future<void> Function(String json)? persist;

  String _bakeryName = '';
  String _currency = defaultCurrency;
  final List<Beneficiary> _beneficiaries = [];
  final List<String> _banks = [];
  final List<Expense> _expenses = [];
  final List<Transfer> _transfers = [];

  /// يحمّل البيانات المحفوظة (أو يبدأ فارغًا في أول تشغيل).
  static Future<AppController> load() async {
    final prefs = await SharedPreferences.getInstance();
    final controller = AppController(
      persist: (json) => prefs.setString(_storageKey, json),
    );
    final saved = prefs.getString(_storageKey);
    if (saved != null) {
      try {
        controller._applyJson(jsonDecode(saved) as Map<String, dynamic>);
      } catch (_) {
        // بيانات تالفة: نبدأ فارغين بدل أن يتعطل التطبيق.
      }
    }
    return controller;
  }

  // ---- القراءة ----
  String get bakeryName => _bakeryName;
  String get displayName => _bakeryName.isEmpty ? defaultAppName : _bakeryName;
  String get currency => _currency;
  List<Beneficiary> get beneficiaries => List.unmodifiable(_beneficiaries);
  List<String> get beneficiaryNames => [for (final b in _beneficiaries) b.name];
  List<String> get banks => List.unmodifiable(_banks);
  List<Expense> get expenses => List.unmodifiable(_expenses);
  List<Transfer> get transfers => List.unmodifiable(_transfers);

  double get totalExpenses => _expenses.fold(0, (sum, e) => sum + e.amount);
  double get totalTransfers => _transfers.fold(0, (sum, t) => sum + t.amount);

  /// الإجمالي = إجمالي المنصرف + إجمالي التحويلات.
  double get grandTotal => totalExpenses + totalTransfers;

  int expenseCountFor(String beneficiary) =>
      _expenses.where((e) => e.name == beneficiary).length;

  double spentBy(String beneficiary) => _expenses
      .where((e) => e.name == beneficiary)
      .fold(0.0, (sum, e) => sum + e.amount);

  /// المتبقي = المبلغ المخصص − ما صُرف له.
  double remainingFor(Beneficiary b) => b.allocation - spentBy(b.name);

  /// نسبة الصرف من 0 إلى 1 (صفر إذا لم يُحدد مبلغ مخصص).
  double progressFor(Beneficiary b) =>
      b.allocation <= 0 ? 0 : (spentBy(b.name) / b.allocation).clamp(0.0, 1.0);

  // ---- الإعدادات ----
  void setBakeryName(String value) {
    _bakeryName = value.trim();
    _changed();
  }

  void setCurrency(String value) {
    _currency = value;
    _changed();
  }

  // ---- السجلات ----
  void addExpense(Expense expense) {
    _expenses.insert(0, expense);
    _registerBeneficiary(expense.name);
    _changed();
  }

  void updateExpense(Expense old, Expense updated) {
    final i = _expenses.indexOf(old);
    if (i < 0) return;
    _expenses[i] = updated;
    _registerBeneficiary(updated.name);
    _changed();
  }

  void updateTransfer(Transfer old, Transfer updated) {
    final i = _transfers.indexOf(old);
    if (i < 0) return;
    _transfers[i] = updated;
    _registerName(_banks, updated.bank);
    _changed();
  }

  void removeTransfer(Transfer transfer) {
    if (_transfers.remove(transfer)) _changed();
  }

  void removeExpense(Expense expense) {
    if (_expenses.remove(expense)) _changed();
  }

  void addTransfer(Transfer transfer) {
    _transfers.insert(0, transfer);
    _registerName(_banks, transfer.bank);
    _changed();
  }

  // ---- المستفيدون والبنوك ----
  bool addBeneficiary(String raw, {double allocation = 0}) {
    final name = raw.trim();
    if (name.isEmpty || _beneficiaries.any((b) => b.name == name)) return false;
    _beneficiaries.add(Beneficiary(name: name, allocation: allocation));
    _changed();
    return true;
  }

  void setAllocation(String name, double allocation) {
    final i = _beneficiaries.indexWhere((b) => b.name == name);
    if (i < 0) return;
    _beneficiaries[i] = _beneficiaries[i].copyWith(allocation: allocation);
    _changed();
  }

  /// يرفض الحذف إذا كان للمستفيد منصرفات، إلا إذا طُلب حذفها معه.
  bool removeBeneficiary(String name, {bool withExpenses = false}) {
    if (expenseCountFor(name) > 0 && !withExpenses) return false;
    _expenses.removeWhere((e) => e.name == name);
    final before = _beneficiaries.length;
    _beneficiaries.removeWhere((b) => b.name == name);
    final removed = _beneficiaries.length < before;
    if (removed) _changed();
    return removed;
  }

  bool addBank(String name) => _addName(_banks, name);

  /// يغيّر اسم البنك وينقل تحويلاته إلى الاسم الجديد.
  /// يعيد false إذا كان الاسم فارغًا أو مستخدمًا لبنك آخر.
  bool renameBank(String oldName, String raw) {
    final name = raw.trim();
    final i = _banks.indexOf(oldName);
    if (i < 0 || name.isEmpty) return false;
    if (name != oldName && _banks.contains(name)) return false;

    _banks[i] = name;
    for (var j = 0; j < _transfers.length; j++) {
      final t = _transfers[j];
      if (t.bank == oldName) {
        _transfers[j] = Transfer(
          operationNumber: t.operationNumber,
          bank: name,
          amount: t.amount,
          date: t.date,
        );
      }
    }
    _changed();
    return true;
  }

  void removeBank(String name) {
    if (_banks.remove(name)) _changed();
  }

  // ---- البيانات ----
  /// يمسح السجلات والقوائم ويُبقي إعدادات الاسم والعملة.
  void clearData() {
    _expenses.clear();
    _transfers.clear();
    _beneficiaries.clear();
    _banks.clear();
    _changed();
  }

  String exportJson() => jsonEncode(_toJson());

  /// يستعيد نسخة احتياطية. يرمي [FormatException] إذا كانت غير صالحة.
  void importJson(String source) {
    try {
      _applyJson(jsonDecode(source) as Map<String, dynamic>);
    } catch (_) {
      throw const FormatException('نسخة احتياطية غير صالحة');
    }
    _changed();
  }

  // ---- داخلي ----
  bool _addName(List<String> list, String raw) {
    final name = raw.trim();
    if (name.isEmpty || list.contains(name)) return false;
    list.add(name);
    _changed();
    return true;
  }

  void _registerBeneficiary(String raw) {
    final name = raw.trim();
    if (name.isNotEmpty && !_beneficiaries.any((b) => b.name == name)) {
      _beneficiaries.add(Beneficiary(name: name));
    }
  }

  void _registerName(List<String> list, String raw) {
    final name = raw.trim();
    if (name.isNotEmpty && !list.contains(name)) list.add(name);
  }

  void _changed() {
    notifyListeners();
    persist?.call(jsonEncode(_toJson()));
  }

  Map<String, dynamic> _toJson() => {
        'version': 1,
        'bakeryName': _bakeryName,
        'currency': _currency,
        'beneficiaries': [for (final b in _beneficiaries) b.toJson()],
        'banks': _banks,
        'expenses': [for (final e in _expenses) e.toJson()],
        'transfers': [for (final t in _transfers) t.toJson()],
      };

  /// يقرأ كل شيء أولًا ثم يطبّقه، حتى لا تتغير الحالة إذا فشلت القراءة.
  void _applyJson(Map<String, dynamic> json) {
    final expenses = [
      for (final e in json['expenses'] as List? ?? const [])
        Expense.fromJson(e as Map<String, dynamic>),
    ];
    final transfers = [
      for (final t in json['transfers'] as List? ?? const [])
        Transfer.fromJson(t as Map<String, dynamic>),
    ];
    final beneficiaries = [
      for (final b in json['beneficiaries'] as List? ?? const [])
        // نسخ قديمة كانت تحفظ الاسم فقط.
        b is String
            ? Beneficiary(name: b)
            : Beneficiary.fromJson(b as Map<String, dynamic>),
    ];
    final banks = [
      for (final b in json['banks'] as List? ?? const []) b as String,
    ];
    final name = json['bakeryName'] as String? ?? '';
    final currency = json['currency'] as String? ?? defaultCurrency;

    _bakeryName = name;
    _currency = currency;
    _beneficiaries
      ..clear()
      ..addAll(beneficiaries);
    _banks
      ..clear()
      ..addAll(banks);
    _expenses
      ..clear()
      ..addAll(expenses);
    _transfers
      ..clear()
      ..addAll(transfers);
  }
}
