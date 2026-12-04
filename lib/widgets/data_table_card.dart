import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import 'app_card.dart';

/// جدول بسيط داخل بطاقة: صف عناوين ثم صفوف البيانات.
class DataTableCard extends StatelessWidget {
  const DataTableCard({
    super.key,
    required this.headers,
    required this.rows,
    required this.flex,
    this.emphasizedColumn,
    this.onRowTap,
  }) : assert(headers.length == flex.length);

  final List<String> headers;
  final List<List<String>> rows;

  /// نسبة عرض كل عمود.
  final List<int> flex;

  /// عمود يُعرض بخط عريض (مثل المبلغ).
  final int? emphasizedColumn;

  /// عند الضغط على صف (فهرسه ضمن [rows]).
  final ValueChanged<int>? onRowTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final headerStyle = textTheme.labelLarge?.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w800,
      color: AppColors.wheatDark,
    );
    final cellStyle = textTheme.bodyMedium?.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w600,
    );

    return AppCard(
      padding: EdgeInsets.zero,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            _Line(cells: headers, flex: flex, style: headerStyle, color: AppColors.wheat),
            if (rows.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('لا توجد بيانات'),
              ),
            for (var i = 0; i < rows.length; i++)
              _Line(
                cells: rows[i],
                flex: flex,
                style: cellStyle,
                showDivider: true,
                emphasizedColumn: emphasizedColumn,
                onTap: onRowTap == null ? null : () => onRowTap!(i),
              ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.cells,
    required this.flex,
    required this.style,
    this.color,
    this.showDivider = false,
    this.emphasizedColumn,
    this.onTap,
  });

  final List<String> cells;
  final List<int> flex;
  final TextStyle? style;
  final Color? color;
  final bool showDivider;
  final int? emphasizedColumn;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: color,
          border: showDivider
              ? const Border(top: BorderSide(color: AppColors.divider))
              : null,
        ),
        child: Row(
          children: [
            for (var i = 0; i < cells.length; i++)
              Expanded(
                flex: flex[i],
                child: Text(
                  cells[i],
                  style: i == emphasizedColumn
                      ? style?.copyWith(fontWeight: FontWeight.w800)
                      : style,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
