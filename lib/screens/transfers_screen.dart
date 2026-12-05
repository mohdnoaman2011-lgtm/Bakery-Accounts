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
import 'add_transfer_screen.dart';

class TransfersScreen extends StatelessWidget {
  const TransfersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    final total = formatMoneyWithCurrency(data.totalTransfers, data.currency);

    return SafeArea(
      child: Column(
        children: [
          const PageHeader(title: 'التحويلات'),
          Expanded(
            child: ListView(
              padding: kPagePadding,
              children: [
                DataTableCard(
                  headers: ReportService.transferHeaders,
                  rows: ReportService.transferRows(data),
                  flex: const [9, 12, 9, 12],
                  emphasizedColumn: 2,
                  onRowTap: (i) => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AddTransferScreen(transfer: data.transfers[i]),
                    ),
                  ),
                ),
                kGap,
                TotalBar(label: 'إجمالي التحويلات', value: total),
                kGap,
                ListActions(
                  addLabel: 'إضافة تحويل',
                  onAdd: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const AddTransferScreen()),
                  ),
                  onExportPdf: () => runExport(
                    context,
                    () => ReportService.exportTransfers(data),
                    hasData: data.transfers.isNotEmpty,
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
