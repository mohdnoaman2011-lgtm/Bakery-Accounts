import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/validators.dart';
import '../models/expense.dart';
import '../state/app_scope.dart';
import '../widgets/form_widgets.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    AppScope.read(context).addExpense(
      Expense(
        name: _nameController.text.trim(),
        amount: tryParseAmount(_amountController.text)!,
        date: _date,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إضافة منصرف')),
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
