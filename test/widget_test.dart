import 'package:flutter_test/flutter_test.dart';

import 'package:bakery_accounts/models/expense.dart';
import 'package:bakery_accounts/models/transfer.dart';
import 'package:bakery_accounts/state/app_controller.dart';

AppController _sample() {
  final c = AppController();
  c.addExpense(Expense(name: 'أحمد', amount: 1500, date: DateTime(2026, 11, 28)));
  c.addExpense(Expense(name: 'محمد', amount: 2300, date: DateTime(2026, 11, 25)));
  c.addTransfer(Transfer(
    operationNumber: '1',
    bank: 'بنك مصر',
    amount: 5000,
    date: DateTime(2026, 11, 27),
  ));
  return c;
}

void main() {
  test('يبدأ التطبيق فارغًا', () {
    final c = AppController();
    expect(c.expenses, isEmpty);
    expect(c.grandTotal, 0);
  });

  test('الإجمالي = إجمالي المنصرف + إجمالي التحويلات', () {
    final c = _sample();
    expect(c.totalExpenses, 3800);
    expect(c.totalTransfers, 5000);
    expect(c.grandTotal, 8800);
  });

  test('تسجيل المستفيد والبنك تلقائيًا، ومنع حذف مستفيد لديه منصرفات', () {
    final c = _sample();
    expect(c.beneficiaryNames, ['أحمد', 'محمد']);
    expect(c.banks, ['بنك مصر']);
    expect(c.removeBeneficiary('أحمد'), isFalse);
    expect(c.addBeneficiary('أحمد'), isFalse);
  });

  test('المتبقي ونسبة الصرف للمستفيد', () {
    final c = _sample()..setAllocation('أحمد', 12000);
    final b = c.beneficiaries.first;
    expect(c.remainingFor(b), 10500);
    expect(c.progressFor(b), closeTo(0.125, 0.0001));
    expect(c.progressFor(c.beneficiaries.last), 0);
  });

  test('تعديل المنصرف وحذفه', () {
    final c = _sample();
    final old = c.expenses.first;
    c.updateExpense(old, Expense(name: old.name, amount: 1000, date: old.date));
    expect(c.totalExpenses, 2500);
    c.removeExpense(c.expenses.first);
    expect(c.totalExpenses, 1500);
  });

  test('تعديل التحويل وحذفه', () {
    final c = _sample();
    final old = c.transfers.first;
    c.updateTransfer(
      old,
      Transfer(operationNumber: '2', bank: 'بنك الخرطوم', amount: 4000, date: old.date),
    );
    expect(c.totalTransfers, 4000);
    expect(c.banks, contains('بنك الخرطوم'));
    c.removeTransfer(c.transfers.first);
    expect(c.totalTransfers, 0);
  });

  test('تعديل اسم البنك ينقل تحويلاته للاسم الجديد', () {
    final c = _sample();
    c.addBank('بنك الخرطوم');
    expect(c.renameBank('بنك مصر', 'بنك فيصل'), isTrue);
    expect(c.banks, ['بنك فيصل', 'بنك الخرطوم']);
    expect(c.transfers.first.bank, 'بنك فيصل');
    expect(c.renameBank('بنك فيصل', 'بنك الخرطوم'), isFalse);
    expect(c.renameBank('بنك فيصل', '  '), isFalse);
  });

  test('النسخة الاحتياطية تُستعاد كما هي، ومسح البيانات يُبقي الإعدادات', () {
    final c = _sample()..setBakeryName('فرن النور');
    final restored = AppController()..importJson(c.exportJson());
    expect(restored.grandTotal, 8800);
    expect(restored.displayName, 'فرن النور');

    restored.clearData();
    expect(restored.expenses, isEmpty);
    expect(restored.displayName, 'فرن النور');
    expect(() => restored.importJson('not json'), throwsFormatException);
  });
}
