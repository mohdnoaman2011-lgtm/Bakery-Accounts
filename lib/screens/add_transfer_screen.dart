import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../core/validators.dart';
import '../models/transfer.dart';
import '../state/app_scope.dart';
import '../widgets/dialogs.dart';
import '../widgets/form_widgets.dart';

/// شاشة إضافة تحويل، أو تعديله/حذفه عند تمرير [transfer].
class AddTransferScreen extends StatefulWidget {
  const AddTransferScreen({super.key, this.transfer});

  /// التحويل المراد تعديله (null عند الإضافة).
  final Transfer? transfer;

  @override
  State<AddTransferScreen> createState() => _AddTransferScreenState();
}

class _AddTransferScreenState extends State<AddTransferScreen> {
  static const _addNewBank = '__add_new_bank__';

  final _formKey = GlobalKey<FormState>();
  late final _operationController = TextEditingController(
    text: widget.transfer?.operationNumber ?? '',
  );
  late final _amountController = TextEditingController(
    text: widget.transfer == null ? '' : _plain(widget.transfer!.amount),
  );
  late String? _bank = widget.transfer?.bank;
  late DateTime _date = widget.transfer?.date ?? DateTime.now();

  /// يتغير عند كل اختيار ليُعاد بناء القائمة بالقيمة الصحيحة.
  int _bankFieldVersion = 0;

  bool get _isEditing => widget.transfer != null;

  static String _plain(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    _operationController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _onBankChanged(String? value) async {
    if (value != _addNewBank) {
      setState(() {
        _bank = value;
        _bankFieldVersion++;
      });
      return;
    }

    final data = AppScope.read(context);
    final name = await showTextInputDialog(
      context,
      title: 'إضافة بنك',
      hint: 'اسم البنك',
    );
    if (!mounted) return;

    if (name != null && name.isNotEmpty) {
      data.addBank(name); // إن كان موجودًا مسبقًا يُكتفى باختياره
      _bank = name;
    }
    setState(() => _bankFieldVersion++);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final data = AppScope.read(context);
    final transfer = Transfer(
      operationNumber: _operationController.text.trim(),
      bank: _bank!,
      amount: tryParseAmount(_amountController.text)!,
      date: _date,
    );
    if (_isEditing) {
      data.updateTransfer(widget.transfer!, transfer);
    } else {
      data.addTransfer(transfer);
    }
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final data = AppScope.read(context);
    final confirmed = await confirmDialog(
      context,
      title: 'حذف هذا التحويل؟',
      message: 'لا يمكن التراجع عن الحذف.',
      confirmLabel: 'حذف',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    data.removeTransfer(widget.transfer!);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    // يُبقي بنك التحويل المعدَّل ضمن الخيارات حتى لو حُذف من قائمة البنوك.
    final banks = [...AppScope.of(context).banks];
    if (_bank != null && !banks.contains(_bank)) banks.add(_bank!);

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'تعديل تحويل' : 'إضافة تحويل')),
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
                      label: 'رقم العملية',
                      child: TextFormField(
                        controller: _operationController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(hintText: 'مثال: 1049'),
                        validator: validateRequired,
                      ),
                    ),
                    kGap,
                    LabeledField(
                      label: 'البنك',
                      child: DropdownButtonFormField<String>(
                        key: ValueKey(_bankFieldVersion),
                        initialValue: _bank,
                        isExpanded: true,
                        hint: const Text('اختر البنك'),
                        items: [
                          for (final bank in banks)
                            DropdownMenuItem(value: bank, child: Text(bank)),
                          const DropdownMenuItem(
                            value: _addNewBank,
                            child: Row(
                              children: [
                                Icon(Icons.add, size: 20),
                                SizedBox(width: 8),
                                Text('إضافة بنك جديد'),
                              ],
                            ),
                          ),
                        ],
                        onChanged: _onBankChanged,
                        validator: (_) => _bank == null ? 'اختر البنك' : null,
                      ),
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
                        label: const Text('حذف التحويل'),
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
