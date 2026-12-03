import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../core/validators.dart';
import '../models/expense.dart';
import '../state/app_scope.dart';
import '../widgets/dialogs.dart';
import '../widgets/form_widgets.dart';

/// شاشة إضافة منصرف، أو تعديله/حذفه عند تمرير [expense].
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key, this.expense, this.initialName});

  /// المنصرف المراد تعديله (null عند الإضافة).
  final Expense? expense;

  /// اسم مستفيد يُعبَّأ مسبقًا عند الإضافة.
  final String? initialName;

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.expense?.name ?? widget.initialName ?? '',
  );
  late final _amountController = TextEditingController(
    text: widget.expense == null ? '' : _plain(widget.expense!.amount),
  );
  late DateTime _date = widget.expense?.date ?? DateTime.now();

  bool get _isEditing => widget.expense != null;

  static String _plain(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final data = AppScope.read(context);
    final expense = Expense(
      name: _nameController.text.trim(),
      amount: tryParseAmount(_amountController.text)!,
      date: _date,
    );
    if (_isEditing) {
      data.updateExpense(widget.expense!, expense);
    } else {
      data.addExpense(expense);
    }
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final data = AppScope.read(context);
    final confirmed = await confirmDialog(
      context,
      title: 'حذف هذا المنصرف؟',
      message: 'لا يمكن التراجع عن الحذف.',
      confirmLabel: 'حذف',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    data.removeExpense(widget.expense!);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'تعديل منصرف' : 'إضافة منصرف')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    LabeledField(
                      label: 'الاسم',
                      child: TextFormField(
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          hintText: 'اسم المستفيد',
                          suffixIcon: Icon(Icons.person_outline),
                        ),
                        validator: validateRequired,
                      ),
                    ),
                    SuggestionChips(
                      items: AppScope.of(context).beneficiaryNames,
                      onSelected: (name) => _nameController.text = name,
                    ),
                    kGap,
                    AmountField(controller: _amountController),
                    kGap,
                    DateField(value: _date, onChanged: (d) => setState(() => _date = d)),
                    if (_isEditing) ...[
                      kGap,
                      OutlinedButton.icon(
                        onPressed: _delete,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.danger,
                          side: const BorderSide(color: AppColors.danger, width: 2),
                        ),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('حذف المنصرف'),
                      ),
                    ],
                  ],
                ),
              ),
              FormActions(onSave: _save),
            ],
          ),
        ),
      ),
    );
  }
}
