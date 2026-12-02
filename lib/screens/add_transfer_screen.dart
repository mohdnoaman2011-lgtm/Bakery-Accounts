import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/validators.dart';
import '../models/transfer.dart';
import '../state/app_scope.dart';
import '../widgets/form_widgets.dart';

class AddTransferScreen extends StatefulWidget {
  const AddTransferScreen({super.key});

  @override
  State<AddTransferScreen> createState() => _AddTransferScreenState();
}

class _AddTransferScreenState extends State<AddTransferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _operationController = TextEditingController();
  final _amountController = TextEditingController();
  final _bankController = TextEditingController();
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _operationController.dispose();
    _bankController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    AppScope.read(context).addTransfer(
      Transfer(
        operationNumber: _operationController.text.trim(),
        bank: _bankController.text.trim(),
        amount: tryParseAmount(_amountController.text)!,
        date: _date,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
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
                      child: TextFormField(
                        controller: _bankController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(hintText: 'اسم البنك'),
                        validator: validateRequired,
                      ),
                    ),
                    SuggestionChips(
                      items: AppScope.of(context).banks,
                      onSelected: (bank) => _bankController.text = bank,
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
