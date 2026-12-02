import 'package:flutter_test/flutter_test.dart';

import 'package:bakery_accounts/state/app_controller.dart';
import 'package:bakery_accounts/state/sample_data.dart';

void main() {
  test('الإجمالي = إجمالي المنصرف + إجمالي التحويلات', () {
    final controller = AppController(
      expenses: sampleExpenses(),
      transfers: sampleTransfers(),
    );

    expect(controller.beneficiaries.length, 5);
    expect(controller.totalExpenses, 9700);
    expect(controller.totalTransfers, 14700);
    expect(controller.grandTotal, 24400);
  });
}
