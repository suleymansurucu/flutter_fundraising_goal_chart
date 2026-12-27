import 'package:intl/intl.dart';

/// Supported currencies. [label] is the value stored in Firestore.
enum Currency {
  dollar('US Dollar', r'$'),
  euro('Euro', '€'),
  turkishLira('Turkish Lira', '₺'),
  pound('British Pound', '£'),
  canadianDollar('Canadian Dollar', r'CA$'),
  australianDollar('Australian Dollar', r'A$');

  const Currency(this.label, this.symbol);
  final String label;
  final String symbol;

  static Currency fromLabel(Object? label) =>
      values.firstWhere((c) => c.label == label, orElse: () => dollar);

  /// Whole amounts are shown without decimals: $1,250 but $1,250.50.
  String format(double amount) {
    final rounded = (amount * 100).round() / 100;
    final pattern = rounded == rounded.roundToDouble() ? '#,##0' : '#,##0.00';
    return '$symbol${NumberFormat(pattern, 'en_US').format(rounded)}';
  }
}

const double maxAmount = 1000000000;

/// Parses amounts typed in either convention: `1,250.50` or `1.250,50`.
/// Returns null when the text is not a positive amount.
double? parseAmount(String input) {
  var text = input.replaceAll(RegExp(r'[\s$€₺£]'), '');
  if (!RegExp(r'^\d[\d.,]*$').hasMatch(text)) return null;
  final lastComma = text.lastIndexOf(',');
  final lastDot = text.lastIndexOf('.');
  if (lastComma >= 0 && lastDot >= 0) {
    final decimal = lastComma > lastDot ? ',' : '.';
    final thousands = decimal == ',' ? '.' : ',';
    text = text.replaceAll(thousands, '').replaceAll(decimal, '.');
  } else if (lastComma >= 0 || lastDot >= 0) {
    final separator = lastComma >= 0 ? ',' : '.';
    final digitsAfter = text.length - 1 - text.lastIndexOf(separator);
    final isDecimal =
        separator.allMatches(text).length == 1 && digitsAfter <= 2;
    final isGrouped = RegExp(r'^[1-9]\d{0,2}([.,]\d{3})+$').hasMatch(text);
    if (!isDecimal && !isGrouped) return null;
    text = text.replaceAll(separator, isDecimal ? '.' : '');
  }
  final value = double.tryParse(text);
  if (value == null) return null;
  final rounded = (value * 100).round() / 100;
  return rounded > 0 && rounded <= maxAmount ? rounded : null;
}
