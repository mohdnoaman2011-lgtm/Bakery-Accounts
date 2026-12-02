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

  test('إعادة تسمية المستفيد تنقل منصرفاته، وحذفه مع المنصرفات', () {
    final c = _sample();
    expect(c.renameBeneficiary('أحمد', 'أحمد علي'), isTrue);
    expect(c.expenseCountFor('أحمد علي'), 1);
    expect(c.renameBeneficiary('أحمد علي', 'محمد'), isFalse);
    expect(c.removeBeneficiary('أحمد علي', withExpenses: true), isTrue);
    expect(c.totalExpenses, 2300);
    expect(c.beneficiaryNames, ['محمد']);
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
