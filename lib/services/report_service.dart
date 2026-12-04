import '../core/formatters.dart';
import '../state/app_controller.dart';
import 'pdf_service.dart';

/// بيانات الجداول وتقارير PDF، مشتركة بين الشاشات والإعدادات.
abstract final class ReportService {
  static const expenseHeaders = ['الاسم', 'المبلغ', 'التاريخ'];
  static const transferHeaders = ['رقم العملية', 'البنك', 'المبلغ', 'التاريخ'];

  /// ترتيب أعمدة ملف PDF (من اليمين إلى اليسار).
  static const expensePdfHeaders = ['التاريخ', 'الاسم', 'المبلغ'];
  static const transferPdfHeaders = ['التاريخ', 'رقم العملية', 'البنك', 'المبلغ'];

  static List<List<String>> expensePdfRows(AppController data) => [
        for (final e in data.expenses)
          [formatDate(e.date), e.name, formatMoney(e.amount)],
      ];

  static List<List<String>> transferPdfRows(AppController data) => [
        for (final t in data.transfers)
          [
            formatDate(t.date),
            '#${t.operationNumber}',
            t.bank,
            formatMoney(t.amount),
          ],
      ];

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
      headers: expensePdfHeaders,
      rows: expensePdfRows(data),
      columnFlex: const [3, 4, 3],
      totalLabel: 'إجمالي المنصرف',
      total: formatMoneyWithCurrency(data.totalExpenses, data.currency),
    );
  }

  static Future<void> exportTransfers(AppController data) {
    return PdfService.shareTable(
      title: 'التحويلات',
      fileName: 'transfers',
      headers: transferPdfHeaders,
      rows: transferPdfRows(data),
      columnFlex: const [3, 2, 4, 3],
      totalLabel: 'إجمالي التحويلات',
      total: formatMoneyWithCurrency(data.totalTransfers, data.currency),
    );
  }
}
