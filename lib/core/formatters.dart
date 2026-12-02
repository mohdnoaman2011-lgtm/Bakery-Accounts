import 'package:intl/intl.dart';

final _money = NumberFormat('#,##0.##', 'en');
final _date = DateFormat('yyyy/MM/dd', 'en');

String formatMoney(num value) => _money.format(value);

String formatMoneyWithCurrency(num value, String currency) =>
    '${formatMoney(value)} $currency';

String formatDate(DateTime date) => _date.format(date);
