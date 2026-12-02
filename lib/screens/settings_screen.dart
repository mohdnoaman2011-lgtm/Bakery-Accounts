import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../services/backup_service.dart';
import '../services/report_service.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../widgets/app_card.dart';
import '../widgets/dialogs.dart';
import '../widgets/page_header.dart';
import 'name_list_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _editName(BuildContext context) async {
    final data = AppScope.read(context);
    final name = await showTextInputDialog(
      context,
      title: 'اسم الفرن',
      initial: data.bakeryName,
      hint: 'اكتب اسم الفرن',
    );
    if (name != null) data.setBakeryName(name);
  }

  Future<void> _pickCurrency(BuildContext context) async {
    final data = AppScope.read(context);
    final picked = await _showSheet<String>(
      context,
      title: 'العملة',
      options: [
        for (final entry in kCurrencies.entries)
          _SheetOption(
            value: entry.key,
            label: entry.value,
            subtitle: entry.key,
            selected: entry.key == data.currency,
          ),
      ],
    );
    if (picked != null) data.setCurrency(picked);
  }

  Future<void> _exportPdf(BuildContext context) async {
    final data = AppScope.read(context);
    final choice = await _showSheet<String>(
      context,
      title: 'تصدير PDF',
      options: const [
        _SheetOption(value: 'expenses', label: 'تقرير المنصرفات', icon: Icons.receipt_long_outlined),
        _SheetOption(value: 'transfers', label: 'تقرير التحويلات', icon: Icons.swap_horiz),
      ],
    );
    if (choice == 'expenses') {
      await ReportService.exportExpenses(data);
    } else if (choice == 'transfers') {
      await ReportService.exportTransfers(data);
    }
  }

  Future<void> _backup(BuildContext context) async {
    final data = AppScope.read(context);
    final choice = await _showSheet<String>(
      context,
      title: 'نسخة احتياطية',
      options: const [
        _SheetOption(value: 'save', label: 'حفظ نسخة على الهاتف', icon: Icons.save_alt),
        _SheetOption(value: 'restore', label: 'استعادة من الهاتف', icon: Icons.folder_open_outlined),
      ],
    );
    if (choice == null || !context.mounted) return;

    if (choice == 'save') {
      try {
        final saved = await BackupService.saveToDevice(data.exportJson());
        if (saved && context.mounted) showSnack(context, 'تم حفظ النسخة الاحتياطية');
      } catch (_) {
        if (context.mounted) showSnack(context, 'تعذر حفظ الملف');
      }
      return;
    }

    final String? content;
    try {
      content = await BackupService.pickFromDevice();
    } catch (_) {
      if (context.mounted) showSnack(context, 'تعذر قراءة الملف');
      return;
    }
    if (content == null || !context.mounted) return;

    final confirmed = await confirmDialog(
      context,
      title: 'استعادة البيانات؟',
      message: 'سيتم استبدال كل البيانات الحالية بمحتوى الملف المختار.',
      confirmLabel: 'استعادة',
      destructive: true,
    );
    if (!confirmed) return;

    try {
      data.importJson(content);
      if (context.mounted) showSnack(context, 'تمت استعادة البيانات');
    } on FormatException {
      if (context.mounted) showSnack(context, 'الملف ليس نسخة احتياطية صالحة');
    }
  }

  Future<void> _clearData(BuildContext context) async {
    final data = AppScope.read(context);
    final confirmed = await confirmDialog(
      context,
      title: 'مسح جميع البيانات؟',
      message: 'سيتم حذف كل المنصرفات والتحويلات والمستفيدين والبنوك. لا يمكن التراجع.',
      confirmLabel: 'مسح',
      destructive: true,
    );
    if (!confirmed) return;
    data.clearData();
    if (context.mounted) showSnack(context, 'تم مسح البيانات');
  }

  void _open(BuildContext context, NameListKind kind) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => NameListScreen(kind: kind)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppController data = AppScope.of(context);

    return SafeArea(
      child: Column(
        children: [
          const PageHeader(title: 'الإعدادات'),
          Expanded(
            child: ListView(
              padding: kPagePadding,
              children: [
                _Group(title: 'عام', tiles: [
                  _Tile(
                    icon: Icons.bakery_dining_outlined,
                    title: 'اسم الفرن',
                    value: data.bakeryName.isEmpty ? 'غير محدد' : data.bakeryName,
                    onTap: () => _editName(context),
                  ),
                  _Tile(
                    icon: Icons.payments_outlined,
                    title: 'العملة',
                    value: data.currency,
                    onTap: () => _pickCurrency(context),
                  ),
                  const _Tile(icon: Icons.language, title: 'اللغة', value: 'العربية'),
                ]),
                kGap,
                _Group(title: 'إدارة', tiles: [
                  _Tile(
                    icon: Icons.groups_outlined,
                    title: 'المستفيدون',
                    value: '${data.beneficiaries.length}',
                    onTap: () => _open(context, NameListKind.beneficiaries),
                  ),
                  _Tile(
                    icon: Icons.account_balance_outlined,
                    title: 'البنوك',
                    value: '${data.banks.length}',
                    onTap: () => _open(context, NameListKind.banks),
                  ),
                ]),
                kGap,
                _Group(title: 'التقارير والنسخ', tiles: [
                  _Tile(
                    icon: Icons.picture_as_pdf_outlined,
                    title: 'تصدير PDF',
                    onTap: () => _exportPdf(context),
                  ),
                  _Tile(
                    icon: Icons.backup_outlined,
                    title: 'نسخة احتياطية',
                    onTap: () => _backup(context),
                  ),
                ]),
                kGap,
                _Group(title: 'البيانات', tiles: [
                  _Tile(
                    icon: Icons.delete_forever_outlined,
                    title: 'مسح جميع البيانات',
                    destructive: true,
                    onTap: () => _clearData(context),
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetOption {
  const _SheetOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.icon,
    this.selected = false,
  });

  final String value;
  final String label;
  final String? subtitle;
  final IconData? icon;
  final bool selected;
}

Future<T?> _showSheet<T>(
  BuildContext context, {
  required String title,
  required List<_SheetOption> options,
}) {
  return showModalBottomSheet<T>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              title,
              style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          for (final option in options)
            ListTile(
              leading: option.icon == null ? null : Icon(option.icon),
              title: Text(option.label),
              subtitle: option.subtitle == null ? null : Text(option.subtitle!),
              trailing: option.selected
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.of(ctx).pop(option.value as T),
            ),
        ],
      ),
    ),
  );
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.tiles});

  final String title;
  final List<_Tile> tiles;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            title,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ),
        const SizedBox(height: 8),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: AppColors.divider),
                tiles[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    this.value,
    this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? Theme.of(context).colorScheme.error : AppColors.ink;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: destructive ? Theme.of(context).colorScheme.errorContainer : AppColors.wheat,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: destructive ? color : AppColors.wheatDark),
      ),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: color)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null)
            Text(value!, style: const TextStyle(color: AppColors.muted)),
          if (onTap != null && !destructive)
            const Icon(Icons.chevron_left, color: AppColors.muted),
        ],
      ),
    );
  }
}
