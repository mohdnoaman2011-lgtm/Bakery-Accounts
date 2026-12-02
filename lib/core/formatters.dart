import 'package:intl/intl.dart';

const currencySymbol = 'ج.س';

final _money = NumberFormat('#,##0.##', 'en');
final _date = DateFormat('yyyy/MM/dd', 'en');

String formatMoney(num value) => _money.format(value);

String formatMoneyWithCurrency(num value) =>
    '${formatMoney(value)} $currencySymbol';

String formatDate(DateTime date) => _date.format(date);
