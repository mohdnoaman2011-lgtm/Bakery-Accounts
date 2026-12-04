import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// يولّد تقرير PDF عربي (RTL) من جدول ويشاركه/يحفظه.
///
/// الأعمدة (و[columnFlex] نسب عرضها) تُمرَّر بترتيب القراءة العربي (من اليمين إلى اليسار)،
/// وتُعكس داخليًا لأن جدول مكتبة pdf يرسم الأعمدة من اليسار إلى اليمين.
///
/// الخط: نسخة مصغّرة من Noto Sans Arabic (assets/fonts/PdfArabic-*.ttf).
/// اخترناه لأنه يحتوي كل أشكال الحروف العربية (المعزولة والبادئة وغيرها)
/// التي تحتاجها مكتبة pdf، بينما يفتقد Cairo بعضها (فيسقط حرف مثل «ي» في «فوري»).
abstract final class PdfService {
  static Future<void> shareTable({
    required String title,
    required String fileName,
    required List<String> headers,
    required List<List<String>> rows,
    required String totalLabel,
    required String total,
    List<int>? columnFlex,
  }) async {
    final doc = await _build(
      title: title,
      headers: headers,
      rows: rows,
      totalLabel: totalLabel,
      total: total,
      columnFlex: columnFlex,
    );
    await Printing.sharePdf(bytes: await doc.save(), filename: '$fileName.pdf');
  }

  static Future<pw.Document> _build({
    required String title,
    required List<String> headers,
    required List<List<String>> rows,
    required String totalLabel,
    required String total,
    List<int>? columnFlex,
  }) async {
    assert(columnFlex == null || columnFlex.length == headers.length);
    final regular = await _loadFont('assets/fonts/PdfArabic-Regular.ttf');
    final bold = await _loadFont('assets/fonts/PdfArabic-Bold.ttf');
    final doc = pw.Document(theme: pw.ThemeData.withFont(base: regular, bold: bold));

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        margin: const pw.EdgeInsets.all(32),
        build: (_) => [
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: headers.reversed.toList(),
            data: [for (final row in rows) row.reversed.toList()],
            cellAlignment: pw.Alignment.centerRight,
            headerAlignment: pw.Alignment.centerRight,
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColor.fromInt(0xFFF3E3CC),
            ),
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            columnWidths: columnFlex == null
                ? null
                : {
                    for (var i = 0; i < columnFlex.length; i++)
                      i: pw.FlexColumnWidth(columnFlex.reversed.toList()[i].toDouble()),
                  },
          ),
          pw.SizedBox(height: 16),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(totalLabel, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text(total, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
    return doc;
  }

  static Future<pw.Font> _loadFont(String asset) async =>
      pw.Font.ttf(await rootBundle.load(asset));
}
