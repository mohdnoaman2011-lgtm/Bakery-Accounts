String? validateRequired(String? value) {
  if (value == null || value.trim().isEmpty) return 'هذا الحقل مطلوب';
  return null;
}

double? tryParseAmount(String? value) =>
    double.tryParse((value ?? '').replaceAll(',', '').trim());

String? validateAmount(String? value) {
  final amount = tryParseAmount(value);
  if (amount == null || amount <= 0) return 'أدخل مبلغًا صحيحًا';
  return null;
}
