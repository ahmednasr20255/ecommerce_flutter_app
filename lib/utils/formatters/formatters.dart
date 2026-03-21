import 'package:intl/intl.dart';

class AppFormatters {
  static String currency(num amount, {String locale = 'en_US', String symbol = '\$'}) {
    final format = NumberFormat.currency(locale: locale, symbol: symbol);
    return format.format(amount);
  }

  static String date(DateTime date, {String pattern = 'yMMMd', String locale = 'en_US'}) {
    final format = DateFormat(pattern, locale);
    return format.format(date);
  }

  static String time(DateTime date, {String pattern = 'jm', String locale = 'en_US'}) {
    final format = DateFormat(pattern, locale);
    return format.format(date);
  }
}

