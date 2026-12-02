import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  final List<String> _beneficiaries = [];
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
  List<String> get beneficiaries => List.unmodifiable(_beneficiaries);
  List<String> get banks => List.unmodifiable(_banks);
  List<Expense> get expenses => List.unmodifiable(_expenses);
  List<Transfer> get transfers => List.unmodifiable(_transfers);

  double get totalExpenses => _expenses.fold(0, (sum, e) => sum + e.amount);
  double get totalTransfers => _transfers.fold(0, (sum, t) => sum + t.amount);

  /// الإجمالي = إجمالي المنصرف + إجمالي التحويلات.
  double get grandTotal => totalExpenses + totalTransfers;

  int expenseCountFor(String beneficiary) =>
      _expenses.where((e) => e.name == beneficiary).length;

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
    _registerName(_beneficiaries, expense.name);
    _changed();
  }

  void addTransfer(Transfer transfer) {
    _transfers.insert(0, transfer);
    _registerName(_banks, transfer.bank);
    _changed();
  }

  // ---- المستفيدون والبنوك ----
  bool addBeneficiary(String name) => _addName(_beneficiaries, name);

  /// يرفض الحذف إذا كان للمستفيد منصرفات مسجلة.
  bool removeBeneficiary(String name) {
    if (expenseCountFor(name) > 0) return false;
    final removed = _beneficiaries.remove(name);
    if (removed) _changed();
    return removed;
  }

  bool addBank(String name) => _addName(_banks, name);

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
        'beneficiaries': _beneficiaries,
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
      for (final b in json['beneficiaries'] as List? ?? const []) b as String,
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
