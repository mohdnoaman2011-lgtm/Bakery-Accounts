import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../state/app_scope.dart';
import '../widgets/app_card.dart';
import '../widgets/beneficiary_tile.dart';
import '../widgets/dialogs.dart';
import 'beneficiary_edit_screen.dart';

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
                    remaining: data.remainingFor(b),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BeneficiaryEditScreen(name: b.name),
                      ),
                    ),
                  );
                }
                final name = banks[i];
                return AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    trailing: IconButton(
                      tooltip: 'حذف',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _removeBank(context, name),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
