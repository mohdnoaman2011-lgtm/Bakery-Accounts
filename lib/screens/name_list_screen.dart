import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../state/app_scope.dart';
import '../widgets/app_card.dart';
import '../widgets/dialogs.dart';

enum NameListKind {
  beneficiaries('المستفيدون', 'اسم المستفيد', 'لا يوجد مستفيدون بعد'),
  banks('البنوك', 'اسم البنك', 'لا توجد بنوك بعد');

  const NameListKind(this.title, this.hint, this.emptyText);

  final String title;
  final String hint;
  final String emptyText;
}

/// شاشة لإدارة قائمة أسماء (المستفيدون أو البنوك): إضافة وحذف.
class NameListScreen extends StatelessWidget {
  const NameListScreen({super.key, required this.kind});

  final NameListKind kind;

  bool get _isBeneficiaries => kind == NameListKind.beneficiaries;

  Future<void> _add(BuildContext context) async {
    final data = AppScope.read(context);
    final name = await showTextInputDialog(
      context,
      title: 'إضافة ${kind.title}',
      hint: kind.hint,
    );
    if (name == null || name.isEmpty) return;

    final added = _isBeneficiaries ? data.addBeneficiary(name) : data.addBank(name);
    if (!added && context.mounted) showSnack(context, 'الاسم موجود بالفعل');
  }

  Future<void> _remove(BuildContext context, String name) async {
    final data = AppScope.read(context);
    if (_isBeneficiaries && data.expenseCountFor(name) > 0) {
      showSnack(context, 'لا يمكن حذف مستفيد لديه منصرفات مسجلة');
      return;
    }
    final confirmed = await confirmDialog(
      context,
      title: 'حذف "$name"؟',
      message: 'سيتم حذفه من القائمة.',
      confirmLabel: 'حذف',
      destructive: true,
    );
    if (!confirmed) return;

    if (_isBeneficiaries) {
      data.removeBeneficiary(name);
    } else {
      data.removeBank(name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    final items = _isBeneficiaries ? data.beneficiaries : data.banks;

    return Scaffold(
      appBar: AppBar(title: Text(kind.title)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context),
        backgroundColor: AppColors.secondary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('إضافة'),
      ),
      body: items.isEmpty
          ? Center(child: Text(kind.emptyText))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final name = items[i];
                return AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: _isBeneficiaries
                        ? Text('عدد المنصرفات: ${data.expenseCountFor(name)}')
                        : null,
                    trailing: IconButton(
                      tooltip: 'حذف',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _remove(context, name),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
