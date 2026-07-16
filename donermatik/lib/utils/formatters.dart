import 'package:intl/intl.dart';

class AppFormatters {
  static final _money = NumberFormat.currency(
    locale: 'tr_TR',
    symbol: '₺',
    decimalDigits: 2,
  );
  static final _wholeMoney = NumberFormat.currency(
    locale: 'tr_TR',
    symbol: '₺',
    decimalDigits: 0,
  );

  static String money(double value) {
    if (!value.isFinite) return '0 ₺';
    return (value == value.roundToDouble() ? _wholeMoney : _money).format(
      value,
    );
  }

  static String decimal(double value) {
    if (!value.isFinite) return '0';
    final digits = value.abs() >= 100 || value == value.roundToDouble()
        ? 0
        : value.abs() >= 10
        ? 1
        : 2;
    return NumberFormat.decimalPatternDigits(
      locale: 'tr_TR',
      decimalDigits: digits,
    ).format(value);
  }

  static double? parseMoney(String input) {
    var value = input.trim().replaceAll('₺', '').replaceAll(' ', '');
    if (value.isEmpty) return null;
    if (value.contains(',')) {
      value = value.replaceAll('.', '').replaceAll(',', '.');
    } else if (RegExp(r'^-?\d{1,3}(\.\d{3})+$').hasMatch(value)) {
      value = value.replaceAll('.', '');
    }
    final parsed = double.tryParse(value);
    return parsed != null && parsed.isFinite ? parsed : null;
  }
}
