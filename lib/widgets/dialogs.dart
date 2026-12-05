import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/validators.dart';

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// نافذة إدخال نص. تعيد النص بعد الحفظ، أو null عند الإلغاء.
Future<String?> showTextInputDialog(
  BuildContext context, {
  required String title,
  String initial = '',
  String hint = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _TextInputDialog(title: title, initial: initial, hint: hint),
  );
}

class _TextInputDialog extends StatefulWidget {
  const _TextInputDialog({
    required this.title,
    required this.initial,
    required this.hint,
  });

  final String title;
  final String initial;
  final String hint;

  @override
  State<_TextInputDialog> createState() => _TextInputDialogState();
}

class _TextInputDialogState extends State<_TextInputDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(hintText: widget.hint),
        onSubmitted: (value) => Navigator.of(context).pop(value.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'تأكيد',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.error,
                )
              : null,
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

class BeneficiaryInput {
  const BeneficiaryInput(this.name, this.allocation);

  final String name;
  final double allocation;
}

/// نافذة إضافة/تعديل مستفيد (الاسم + المبلغ المخصص).
Future<BeneficiaryInput?> showBeneficiaryDialog(
  BuildContext context, {
  required String title,
  String initialName = '',
  double initialAllocation = 0,
  bool nameEditable = true,
}) {
  return showDialog<BeneficiaryInput>(
    context: context,
    builder: (_) => _BeneficiaryDialog(
      title: title,
      initialName: initialName,
      initialAllocation: initialAllocation,
      nameEditable: nameEditable,
    ),
  );
}

class _BeneficiaryDialog extends StatefulWidget {
  const _BeneficiaryDialog({
    required this.title,
    required this.initialName,
    required this.initialAllocation,
    required this.nameEditable,
  });

  final String title;
  final String initialName;
  final double initialAllocation;
  final bool nameEditable;

  @override
  State<_BeneficiaryDialog> createState() => _BeneficiaryDialogState();
}

class _BeneficiaryDialogState extends State<_BeneficiaryDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initialName);
  late final _allocation = TextEditingController(
    text: widget.initialAllocation > 0 ? _plain(widget.initialAllocation) : '',
  );

  static String _plain(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    _name.dispose();
    _allocation.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      BeneficiaryInput(_name.text.trim(), tryParseAmount(_allocation.text) ?? 0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              enabled: widget.nameEditable,
              autofocus: widget.nameEditable,
              decoration: const InputDecoration(labelText: 'اسم المستفيد'),
              validator: validateRequired,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _allocation,
              autofocus: !widget.nameEditable,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
              decoration: const InputDecoration(labelText: 'المبلغ المخصص'),
              validator: (v) => (v == null || v.trim().isEmpty) ? null : validateAmount(v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        FilledButton(onPressed: _submit, child: const Text('حفظ')),
      ],
    );
  }
}

/// ينفّذ تصدير تقرير: ينبّه إن لم توجد بيانات، ثم يعرض "جارٍ التجهيز"،
/// ويعرض رسالة واضحة عند الفشل.
Future<void> runExport(
  BuildContext context,
  Future<void> Function() job, {
  required bool hasData,
}) async {
  if (!hasData) {
    showSnack(context, 'لا توجد بيانات لحفظها');
    return;
  }
  showSnack(context, 'جارٍ تجهيز التقرير...');
  try {
    await job();
  } catch (e, stack) {
    debugPrint('PDF export failed: $e\n$stack');
    if (context.mounted) showSnack(context, 'تعذر إنشاء التقرير');
  }
}
