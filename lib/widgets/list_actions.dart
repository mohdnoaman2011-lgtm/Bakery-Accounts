import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

/// زر الإضافة + زر حفظ PDF أسفل الجداول.
class ListActions extends StatelessWidget {
  const ListActions({
    super.key,
    required this.addLabel,
    required this.onAdd,
    required this.onExportPdf,
  });

  final String addLabel;
  final VoidCallback onAdd;
  final VoidCallback onExportPdf;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: onAdd,
            style: FilledButton.styleFrom(backgroundColor: AppColors.secondary),
            icon: const Icon(Icons.add),
            label: Text(addLabel),
          ),
        ),
        const SizedBox(width: 10),
        OutlinedButton.icon(
          onPressed: onExportPdf,
          icon: const Icon(Icons.download),
          label: const Text('حفظ PDF'),
        ),
      ],
    );
  }
}
