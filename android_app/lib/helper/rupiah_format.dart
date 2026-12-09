import 'package:intl/intl.dart';

class RupiahFormat {
  static String convertToIdr(dynamic number, int decimalDigit) {
    NumberFormat currencyFormatter = NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: decimalDigit,
    );
    // Tangani kemungkinan null atau error parsing
    if (number == null) return currencyFormatter.format(0);
    try {
      return currencyFormatter.format(num.parse(number.toString()));
    } catch (e) {
      return currencyFormatter.format(0);
    }
  }
}