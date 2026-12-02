import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/validators.dart';
import '../models/transfer.dart';
import '../state/app_scope.dart';
import '../widgets/dialogs.dart';
import '../widgets/form_widgets.dart';

class AddTransferScreen extends StatefulWidget {
  const AddTransferScreen({super.key});

  @override
  State<AddTransferScreen> createState() => _AddTransferScreenState();
}

class _AddTransferScreenState extends State<AddTransferScreen> {
  static const _addNewBank = '__add_new_bank__';

  final _formKey = GlobalKey<FormState>();
  final _operationController = TextEditingController();
  final _amountController = TextEditingController();
  String? _bank;
  DateTime _date = DateTime.now();

  /// يتغير عند كل اختيار ليُعاد بناء القائمة بالقيمة الصحيحة.
  int _bankFieldVersion = 0;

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

    AppScope.read(context).addTransfer(
      Transfer(
        operationNumber: _operationController.text.trim(),
        bank: _bank!,
        amount: tryParseAmount(_amountController.text)!,
        date: _date,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final banks = AppScope.of(context).banks;

    return Scaffold(
      appBar: AppBar(title: const Text('إضافة تحويل')),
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
                        initialValue: banks.contains(_bank) ? _bank : null,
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
