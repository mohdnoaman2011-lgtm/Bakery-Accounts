import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../models/beneficiary.dart';
import '../state/app_scope.dart';
import '../widgets/app_card.dart';
import '../widgets/beneficiary_tile.dart';
import '../widgets/dialogs.dart';

enum NameListKind {
  beneficiaries('المستفيدون', 'اسم المستفيد', 'لا يوجد مستفيدون بعد'),
  banks('البنوك', 'اسم البنك', 'لا توجد بنوك بعد');

  const NameListKind(this.title, this.hint, this.emptyText);

  final String title;
  final String hint;
  final String emptyText;
}

/// شاشة لإدارة قائمة (المستفيدون أو البنوك): إضافة وتعديل وحذف.
class NameListScreen extends StatelessWidget {
  const NameListScreen({super.key, required this.kind});

  final NameListKind kind;

  bool get _isBeneficiaries => kind == NameListKind.beneficiaries;

  Future<void> _add(BuildContext context) async {
    final data = AppScope.read(context);
    final bool added;

    if (_isBeneficiaries) {
      final input = await showBeneficiaryDialog(context, title: 'إضافة مستفيد');
      if (input == null) return;
      added = data.addBeneficiary(input.name, allocation: input.allocation);
    } else {
      final name = await showTextInputDialog(
        context,
        title: 'إضافة بنك',
        hint: kind.hint,
      );
      if (name == null || name.isEmpty) return;
      added = data.addBank(name);
    }
    if (!added && context.mounted) showSnack(context, 'الاسم موجود بالفعل');
  }

  /// تعديل المبلغ المخصص أو حذف المستفيد (من الإعدادات).
  Future<void> _beneficiaryActions(BuildContext context, Beneficiary b) async {
    final data = AppScope.read(context);
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('تعديل المبلغ المخصص'),
              onTap: () => Navigator.of(ctx).pop('edit'),
            ),
            ListTile(
              leading: Icon(Icons.delete_outline, color: Theme.of(ctx).colorScheme.error),
              title: const Text('حذف المستفيد'),
              onTap: () => Navigator.of(ctx).pop('delete'),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;

    if (choice == 'edit') {
      final input = await showBeneficiaryDialog(
        context,
        title: 'تعديل المبلغ المخصص',
        initialName: b.name,
        initialAllocation: b.allocation,
        nameEditable: false,
      );
      if (input != null) data.setAllocation(b.name, input.allocation);
      return;
    }

    final count = data.expenseCountFor(b.name);
    final confirmed = await confirmDialog(
      context,
      title: 'حذف "${b.name}"؟',
      message: count > 0
          ? 'لديه $count منصرفات مسجلة وسيتم حذفها أيضًا. لا يمكن التراجع.'
          : 'سيتم حذفه من القائمة.',
      confirmLabel: 'حذف',
      destructive: true,
    );
    if (confirmed) data.removeBeneficiary(b.name, withExpenses: true);
  }

  Future<void> _renameBank(BuildContext context, String name) async {
    final data = AppScope.read(context);
    final newName = await showTextInputDialog(
      context,
      title: 'تعديل اسم البنك',
      initial: name,
      hint: kind.hint,
    );
    if (newName == null || newName == name) return;
    if (!data.renameBank(name, newName) && context.mounted) {
      showSnack(context, newName.isEmpty ? 'اكتب اسم البنك' : 'الاسم موجود بالفعل');
    }
  }

  Future<void> _removeBank(BuildContext context, String name) async {
    final data = AppScope.read(context);
    final confirmed = await confirmDialog(
      context,
      title: 'حذف "$name"؟',
      message: 'سيتم حذفه من القائمة.',
      confirmLabel: 'حذف',
      destructive: true,
    );
    if (confirmed) data.removeBank(name);
  }

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    final beneficiaries = data.beneficiaries;
    final banks = data.banks;
    final count = _isBeneficiaries ? beneficiaries.length : banks.length;

    return Scaffold(
      appBar: AppBar(title: Text(kind.title)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context),
        backgroundColor: AppColors.secondary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('إضافة'),
      ),
      body: count == 0
          ? Center(child: Text(kind.emptyText))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              itemCount: count,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                if (_isBeneficiaries) {
                  final b = beneficiaries[i];
                  return BeneficiaryTile(
                    rank: i + 1,
                    name: b.name,
                    amount: data.spentBy(b.name),
                    onTap: () => _beneficiaryActions(context, b),
                  );
                }
                final name = banks[i];
                return AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    onTap: () => _renameBank(context, name),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'تعديل',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _renameBank(context, name),
                        ),
                        IconButton(
                          tooltip: 'حذف',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _removeBank(context, name),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
