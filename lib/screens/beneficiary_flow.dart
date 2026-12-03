import 'package:material_ui/material_ui.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/expense.dart';
import '../state/app_scope.dart';
import 'add_expense_screen.dart';

/// عند الضغط على مستفيد:
/// - بلا منصرفات: تُفتح شاشة إضافة منصرف باسمه.
/// - له منصرف واحد: يُفتح للتعديل أو الحذف مباشرة.
/// - له أكثر من منصرف: يختار المنصرف من قائمة ثم يُفتح.
Future<void> openBeneficiaryExpense(BuildContext context, String name) async {
  final data = AppScope.read(context);
  final navigator = Navigator.of(context);
  final expenses = data.expenses.where((e) => e.name == name).toList();

  if (expenses.isEmpty) {
    await navigator.push(MaterialPageRoute<void>(
      builder: (_) => AddExpenseScreen(initialName: name),
    ));
    return;
  }

  Expense? target = expenses.length == 1 ? expenses.first : null;
  if (target == null) {
    target = await showModalBottomSheet<Expense>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => _ExpensePicker(name: name, expenses: expenses, currency: data.currency),
    );
    if (target == null) return;
  }

  await navigator.push(MaterialPageRoute<void>(
    builder: (_) => AddExpenseScreen(expense: target),
  ));
}

class _ExpensePicker extends StatelessWidget {
  const _ExpensePicker({
    required this.name,
    required this.expenses,
    required this.currency,
  });

  final String name;
  final List<Expense> expenses;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'منصرفات $name',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final e in expenses)
                    ListTile(
                      title: Text(
                        '${formatMoney(e.amount)} $currency',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(formatDate(e.date)),
                      trailing: const Icon(Icons.chevron_left, color: AppColors.muted),
                      onTap: () => Navigator.of(context).pop(e),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
