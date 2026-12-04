import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

/// يولّد تقرير PDF عربي من جدول ويشاركه/يحفظه.
///
/// يُبنى التقرير من HTML بخط Cairo المدمج ويُحوَّل إلى PDF عبر محرك الهاتف،
/// فيُشكَّل النص العربي بنفس طريقة التطبيق (دون حروف ناقصة).
/// الأعمدة تُمرَّر بترتيب القراءة العربي: أول عمود يظهر في أقصى اليمين.
abstract final class PdfService {
  static const _escape = HtmlEscape();

  static Future<void> shareTable({
    required String title,
    required String fileName,
    required List<String> headers,
    required List<List<String>> rows,
    required String totalLabel,
    required String total,
  }) async {
    final html = await _buildHtml(
      title: title,
      headers: headers,
      rows: rows,
      totalLabel: totalLabel,
      total: total,
    );
    final bytes = await Printing.convertHtml(html: html, format: PdfPageFormat.a4);
    await Printing.sharePdf(bytes: bytes, filename: '$fileName.pdf');
  }

  static Future<String> _buildHtml({
    required String title,
    required List<String> headers,
    required List<List<String>> rows,
    required String totalLabel,
    required String total,
  }) async {
    final regular = await _fontBase64('assets/fonts/Cairo-Regular.ttf');
    final bold = await _fontBase64('assets/fonts/Cairo-Bold.ttf');

    final head = headers.map((h) => '<th>${_escape.convert(h)}</th>').join();
    final body = rows
        .map((row) => '<tr>${row.map((c) => '<td>${_escape.convert(c)}</td>').join()}</tr>')
        .join();

    return '''
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<style>
@font-face { font-family: 'CairoPdf'; font-weight: 400;
  src: url(data:font/ttf;base64,$regular) format('truetype'); }
@font-face { font-family: 'CairoPdf'; font-weight: 700;
  src: url(data:font/ttf;base64,$bold) format('truetype'); }
* { box-sizing: border-box; }
body { margin: 0; padding: 32px; font-family: 'CairoPdf', sans-serif; color: #000; font-size: 14px; }
h1 { font-size: 22px; font-weight: 700; margin: 0 0 16px; }
table { width: 100%; border-collapse: collapse; }
thead { display: table-header-group; }
tr { page-break-inside: avoid; }
th, td { border: 1px solid #000; padding: 7px 10px; text-align: right; }
th { background: #F3E3CC; font-weight: 700; }
.total { display: flex; justify-content: space-between; margin-top: 16px; font-weight: 700; }
</style>
</head>
<body>
<h1>${_escape.convert(title)}</h1>
<table>
<thead><tr>$head</tr></thead>
<tbody>$body</tbody>
</table>
<div class="total"><span>${_escape.convert(totalLabel)}</span><span>${_escape.convert(total)}</span></div>
</body>
</html>
''';
  }

  static Future<String> _fontBase64(String asset) async {
    final data = await rootBundle.load(asset);
    return base64Encode(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
  }
}
