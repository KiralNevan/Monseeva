import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../data/models.dart';

/// Pembuat & penyimpan berkas CSV ekspor transaksi.
///
/// Murni tanpa dependency eksternal: membangun string CSV lalu menulis ke
/// berkas. Kolom mengikuti format umum supaya bisa dibuka di Excel/Sheets.
class CsvExporter {
  const CsvExporter._();

  /// Nama-nama kolom header.
  static const List<String> headers = <String>[
    'Tanggal',
    'Tipe',
    'Kategori',
    'Catatan',
    'Nominal',
  ];

  /// Bangun isi CSV (dengan BOM agar Excel membaca UTF-8 dengan benar).
  ///
  /// [transactions] akan diurutkan naik berdasarkan tanggal.
  /// [categoryNameById] memetakan id kategori ke namanya.
  static String build(
    List<Transaction> transactions,
    Map<String, String> categoryNameById,
  ) {
    final List<Transaction> sorted = List<Transaction>.of(transactions)
      ..sort((Transaction a, Transaction b) => a.date.compareTo(b.date));

    final StringBuffer buffer = StringBuffer();
    buffer.write('\uFEFF'); // BOM UTF-8
    buffer.writeln(headers.map(_escape).join(','));

    for (final Transaction t in sorted) {
      final String tanggal = _formatDate(t.date);
      final String tipe = t.type == 'income' ? 'Pemasukan' : 'Pengeluaran';
      final String kategori = categoryNameById[t.categoryId] ?? t.categoryId;
      buffer.writeln(
        <String>[
          _escape(tanggal),
          _escape(tipe),
          _escape(kategori),
          _escape(t.note),
          _escape(t.amount.toString()),
        ].join(','),
      );
    }
    return buffer.toString();
  }

  /// Tulis CSV ke folder aplikasi, mengembalikan path berkasnya.
  ///
  /// [filename] opsional; default memakai stempel waktu.
  static Future<File> save(
    String csv, {
    String? filename,
  }) async {
    final Directory dir = await getApplicationDocumentsDirectory();
    final Directory exportDir = Directory(p.join(dir.path, 'monseeva_exports'));
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }
    final String name = filename ?? 'transaksi_${_timestamp()}.csv';
    final File file = File(p.join(exportDir.path, name));
    return file.writeAsString(csv);
  }

  /// Tulis CSV ke folder sementara untuk dibagikan lewat share sheet.
  ///
  /// [filename] opsional; default memakai stempel waktu.
  static Future<File> saveToTemp(
    String csv, {
    String? filename,
  }) async {
    final Directory dir = await getTemporaryDirectory();
    final String name = filename ?? 'transaksi_${_timestamp()}.csv';
    final File file = File(p.join(dir.path, name));
    return file.writeAsString(csv, flush: true);
  }

  static String _formatDate(DateTime d) {
    final String day = d.day.toString().padLeft(2, '0');
    final String month = d.month.toString().padLeft(2, '0');
    return '$day/$month/${d.year}';
  }

  static String _timestamp() {
    final DateTime n = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${n.year}${two(n.month)}${two(n.day)}_'
        '${two(n.hour)}${two(n.minute)}${two(n.second)}';
  }

  /// Bungkus nilai dengan tanda kutip bila mengandung karakter khusus.
  static String _escape(String value) {
    final bool needsQuote = value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuote) return value;
    final String escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }
}
