import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../core/validators.dart';
import '../state/app_scope.dart';
import '../widgets/app_card.dart';
import '../widgets/dialogs.dart';
import '../widgets/form_widgets.dart';

/// شاشة تعديل مستفيد (الاسم والمبلغ المخصص) أو حذفه.
class BeneficiaryEditScreen extends StatefulWidget {
  const BeneficiaryEditScreen({super.key, required this.name});

  final String name;

  @override
  State<BeneficiaryEditScreen> createState() => _BeneficiaryEditScreenState();
}

class _BeneficiaryEditScreenState extends State<BeneficiaryEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _allocationController;

  @override
  void initState() {
    super.initState();
    final data = AppScope.read(context);
    final current = data.beneficiaries.firstWhere((b) => b.name == widget.name);
    _nameController = TextEditingController(text: current.name);
    _allocationController = TextEditingController(
      text: current.allocation > 0 ? _plain(current.allocation) : '',
    );
  }

  static String _plain(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    _nameController.dispose();
    _allocationController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final data = AppScope.read(context);
    final newName = _nameController.text.trim();
    if (!data.renameBeneficiary(widget.name, newName)) {
      showSnack(context, 'الاسم موجود بالفعل');
      return;
    }
    data.setAllocation(newName, tryParseAmount(_allocationController.text) ?? 0);
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final data = AppScope.read(context);
    final count = data.expenseCountFor(widget.name);
    final confirmed = await confirmDialog(
      context,
      title: 'حذف "${widget.name}"؟',
      message: count > 0
          ? 'لديه $count منصرفات مسجلة وسيتم حذفها أيضًا. لا يمكن التراجع.'
          : 'سيتم حذفه من القائمة.',
      confirmLabel: 'حذف',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    data.removeBeneficiary(widget.name, withExpenses: true);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    final matches = data.beneficiaries.where((b) => b.name == widget.name);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('تعديل مستفيد')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (matches.isNotEmpty)
                      _Summary(
                        allocation: matches.first.allocation,
                        spent: data.spentBy(widget.name),
                        remaining: data.remainingFor(matches.first),
                        currency: data.currency,
                      ),
                    kGap,
                    LabeledField(
                      label: 'الاسم',
                      child: TextFormField(
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(hintText: 'اسم المستفيد'),
                        validator: validateRequired,
                      ),
                    ),
                    kGap,
                    LabeledField(
                      label: 'المبلغ المخصص',
                      child: TextFormField(
                        controller: _allocationController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(hintText: '0.00', suffixText: data.currency),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? null : validateAmount(v),
                      ),
                    ),
                    kGap,
                    OutlinedButton.icon(
                      onPressed: _delete,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.danger,
                        side: const BorderSide(color: AppColors.danger, width: 2),
                      ),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('حذف المستفيد'),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'تعديل الاسم ينقل منصرفاته إلى الاسم الجديد.',
                      style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
                    ),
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

class _Summary extends StatelessWidget {
  const _Summary({
    required this.allocation,
    required this.spent,
    required this.remaining,
    required this.currency,
  });

  final double allocation;
  final double spent;
  final double remaining;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _Stat(label: 'المخصص', value: allocation, currency: currency),
          _Stat(label: 'المنصرف', value: spent, currency: currency),
          _Stat(label: 'المتبقي', value: remaining, currency: currency, color: AppColors.danger),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.currency,
    this.color = AppColors.ink,
  });

  final String label;
  final double value;
  final String currency;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(label, style: textTheme.bodySmall?.copyWith(color: AppColors.muted)),
        const SizedBox(height: 2),
        Text(
          formatMoney(value),
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: color),
        ),
        Text(currency, style: textTheme.bodySmall?.copyWith(color: AppColors.muted)),
      ],
    );
  }
}
