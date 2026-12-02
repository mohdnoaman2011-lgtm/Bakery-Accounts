import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/formatters.dart';
import '../services/pdf_service.dart';
import '../state/app_scope.dart';
import '../widgets/data_table_card.dart';
import '../widgets/list_actions.dart';
import '../widgets/page_header.dart';
import '../widgets/total_bar.dart';
import 'add_expense_screen.dart';

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  static const _headers = ['الاسم', 'المبلغ', 'التاريخ'];

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    final rows = [
      for (final e in data.expenses)
        [e.name, formatMoney(e.amount), formatDate(e.date)],
    ];
    final total = formatMoneyWithCurrency(data.totalExpenses);

    return SafeArea(
      child: Column(
        children: [
          const PageHeader(title: 'المنصرفات'),
          Expanded(
            child: ListView(
              padding: kPagePadding,
              children: [
                DataTableCard(
                  headers: _headers,
                  rows: rows,
                  flex: const [14, 10, 10],
                  emphasizedColumn: 1,
                ),
                kGap,
                TotalBar(label: 'إجمالي المنصرف', value: total),
                kGap,
                ListActions(
                  addLabel: 'إضافة منصرف',
                  onAdd: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const AddExpenseScreen()),
                  ),
                  onExportPdf: () => PdfService.shareTable(
                    title: 'المنصرفات',
                    fileName: 'expenses',
                    headers: _headers,
                    rows: rows,
                    totalLabel: 'إجمالي المنصرف',
                    total: total,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
