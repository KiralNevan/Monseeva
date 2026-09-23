import 'package:intl/intl.dart';

/// Formatter mata uang Rupiah (IDR).
class RupiahFormatter {
  const RupiahFormatter._();

  static final NumberFormat _fmt = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  /// Format ke "Rp 25.000".
  static String format(int amount) => _fmt.format(amount);

  /// Bersihkan string jadi int.
  static int? parse(String value) {
    final String cleaned = value.replaceAll(RegExp(r'[^\d]'), '');
    if (cleaned.isEmpty) return null;
    return int.tryParse(cleaned);
  }
}
