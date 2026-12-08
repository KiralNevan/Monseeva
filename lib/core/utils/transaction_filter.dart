import '../../data/models.dart';

/// Kunci bulan dalam format `yyyy-MM`.
String monthKey(DateTime date) {
  return '${date.year}-${date.month.toString().padLeft(2, '0')}';
}

/// Filter transaksi berdasarkan bulan dan/atau kategori.
///
/// Parameter null berarti "semua". Data sudah dimuat di memori karena
/// aplikasi offline-first dan jumlah transaksi per user masih wajar.
List<Transaction> filterTransactions(
  List<Transaction> transactions, {
  int? year,
  int? month,
  String? categoryId,
}) {
  return transactions.where((Transaction t) {
    if (year != null && t.date.year != year) return false;
    if (month != null && t.date.month != month) return false;
    if (categoryId != null && t.categoryId != categoryId) return false;
    return true;
  }).toList();
}

/// Bulan-bulan yang punya transaksi, terbaru lebih dulu.
List<DateTime> availableMonths(List<Transaction> transactions) {
  final Map<String, DateTime> byKey = <String, DateTime>{};
  for (final Transaction t in transactions) {
    byKey[monthKey(t.date)] = DateTime(t.date.year, t.date.month);
  }
  final List<DateTime> months = byKey.values.toList()
    ..sort((DateTime a, DateTime b) => b.compareTo(a));
  return months;
}
