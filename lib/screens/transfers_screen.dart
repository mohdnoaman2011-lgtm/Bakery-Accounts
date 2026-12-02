import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/formatters.dart';
import '../services/pdf_service.dart';
import '../state/app_scope.dart';
import '../widgets/data_table_card.dart';
import '../widgets/list_actions.dart';
import '../widgets/page_header.dart';
import '../widgets/total_bar.dart';
import 'add_transfer_screen.dart';

class TransfersScreen extends StatelessWidget {
  const TransfersScreen({super.key});

  static const _headers = ['رقم العملية', 'البنك', 'المبلغ', 'التاريخ'];

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    final rows = [
      for (final t in data.transfers)
        ['#${t.operationNumber}', t.bank, formatMoney(t.amount), formatDate(t.date)],
    ];
    final total = formatMoneyWithCurrency(data.totalTransfers);

    return SafeArea(
      child: Column(
        children: [
          const PageHeader(title: 'التحويلات'),
          Expanded(
            child: ListView(
              padding: kPagePadding,
              children: [
                DataTableCard(
                  headers: _headers,
                  rows: rows,
                  flex: const [9, 13, 10, 10],
                  emphasizedColumn: 2,
                ),
                kGap,
                TotalBar(label: 'إجمالي التحويلات', value: total),
                kGap,
                ListActions(
                  addLabel: 'إضافة تحويل',
                  onAdd: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const AddTransferScreen()),
                  ),
                  onExportPdf: () => PdfService.shareTable(
                    title: 'التحويلات',
                    fileName: 'transfers',
                    headers: _headers,
                    rows: rows,
                    totalLabel: 'إجمالي التحويلات',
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
