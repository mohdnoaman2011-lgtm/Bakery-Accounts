import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/formatters.dart';
import '../services/report_service.dart';
import '../state/app_scope.dart';
import '../widgets/data_table_card.dart';
import '../widgets/dialogs.dart';
import '../widgets/list_actions.dart';
import '../widgets/page_header.dart';
import '../widgets/total_bar.dart';
import 'add_expense_screen.dart';

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    final total = formatMoneyWithCurrency(data.totalExpenses, data.currency);

    return SafeArea(
      child: Column(
        children: [
          const PageHeader(title: 'المنصرفات'),
          Expanded(
            child: ListView(
              padding: kPagePadding,
              children: [
                DataTableCard(
                  headers: ReportService.expenseHeaders,
                  rows: ReportService.expenseRows(data),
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
                  onExportPdf: () => runExport(
                    context,
                    () => ReportService.exportExpenses(data),
                    hasData: data.expenses.isNotEmpty,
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
