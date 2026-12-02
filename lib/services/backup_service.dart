import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';

/// حفظ النسخة الاحتياطية كملف JSON على الهاتف واستعادتها منه.
abstract final class BackupService {
  /// يفتح نافذة "حفظ باسم". يعيد false إذا ألغى المستخدم.
  static Future<bool> saveToDevice(String json) async {
    final stamp = DateFormat('yyyyMMdd_HHmm', 'en').format(DateTime.now());
    final saved = await FilePicker.saveFile(
      dialogTitle: 'حفظ النسخة الاحتياطية',
      fileName: 'bakery_backup_$stamp.json',
      bytes: Uint8List.fromList(utf8.encode(json)),
    );
    return saved != null;
  }

  /// يفتح منتقي الملفات ويعيد محتوى الملف، أو null إذا ألغى المستخدم.
  static Future<String?> pickFromDevice() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (file == null) return null;
    return utf8.decode(await file.readAsBytes());
  }
}
