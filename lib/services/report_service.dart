import '../core/formatters.dart';
import '../state/app_controller.dart';
import 'pdf_service.dart';

/// بيانات الجداول وتقارير PDF، مشتركة بين الشاشات والإعدادات.
abstract final class ReportService {
  static const expenseHeaders = ['الاسم', 'المبلغ', 'التاريخ'];
  static const transferHeaders = ['رقم العملية', 'البنك', 'المبلغ', 'التاريخ'];

  static List<List<String>> expenseRows(AppController data) => [
        for (final e in data.expenses)
          [e.name, formatMoney(e.amount), formatDate(e.date)],
      ];

  static List<List<String>> transferRows(AppController data) => [
        for (final t in data.transfers)
          [
            '#${t.operationNumber}',
            t.bank,
            formatMoney(t.amount),
            formatDate(t.date),
          ],
      ];

  static Future<void> exportExpenses(AppController data) {
    return PdfService.shareTable(
      title: 'المنصرفات',
      fileName: 'expenses',
      headers: expenseHeaders,
      rows: expenseRows(data),
      totalLabel: 'إجمالي المنصرف',
      total: formatMoneyWithCurrency(data.totalExpenses, data.currency),
    );
  }

  static Future<void> exportTransfers(AppController data) {
    return PdfService.shareTable(
      title: 'التحويلات',
      fileName: 'transfers',
      headers: transferHeaders,
      rows: transferRows(data),
      totalLabel: 'إجمالي التحويلات',
      total: formatMoneyWithCurrency(data.totalTransfers, data.currency),
    );
  }
}
