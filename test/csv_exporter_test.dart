import 'package:flutter_test/flutter_test.dart';
import 'package:monseeva/core/utils/csv_exporter.dart';
import 'package:monseeva/data/models.dart';

Transaction _tx({
  String id = 't1',
  String type = 'expense',
  int amount = 25000,
  String categoryId = 'c1',
  String note = 'seblak',
  required DateTime date,
}) {
  return Transaction(
    id: id,
    type: type,
    amount: amount,
    categoryId: categoryId,
    note: note,
    date: date,
    createdAt: date,
  );
}

void main() {
  test('build: menyertakan header dengan BOM UTF-8', () {
    final String csv = CsvExporter.build(<Transaction>[], <String, String>{});

    expect(csv.startsWith('\uFEFF'), isTrue);
    expect(csv.contains('Tanggal,Tipe,Kategori,Catatan,Nominal'), isTrue);
  });

  test('build: menerjemahkan tipe & nama kategori', () {
    final String csv = CsvExporter.build(
      <Transaction>[
        _tx(type: 'income', categoryId: 'c1', date: DateTime(2025, 1, 5)),
        _tx(
          id: 't2',
          type: 'expense',
          categoryId: 'c2',
          date: DateTime(2025, 1, 6),
        ),
      ],
      <String, String>{'c1': 'Uang Saku', 'c2': 'Makan/Minum'},
    );

    expect(csv.contains('Pemasukan'), isTrue);
    expect(csv.contains('Pengeluaran'), isTrue);
    expect(csv.contains('Uang Saku'), isTrue);
    // Nama kategori berisi '/' tidak perlu dikutip.
    expect(csv.contains('Makan/Minum'), isTrue);
  });

  test('build: mengurutkan transaksi naik berdasarkan tanggal', () {
    final String csv = CsvExporter.build(
      <Transaction>[
        _tx(id: 'b', note: 'kedua', date: DateTime(2025, 3, 2)),
        _tx(id: 'a', note: 'pertama', date: DateTime(2025, 1, 1)),
      ],
      <String, String>{},
    );

    final int pertama = csv.indexOf('pertama');
    final int kedua = csv.indexOf('kedua');
    expect(pertama, greaterThan(0));
    expect(pertama, lessThan(kedua));
  });

  test('build: format tanggal dd/MM/yyyy', () {
    final String csv = CsvExporter.build(
      <Transaction>[_tx(date: DateTime(2025, 7, 9))],
      <String, String>{},
    );

    expect(csv.contains('09/07/2025'), isTrue);
  });

  test('build: fallback ke id kategori bila nama tidak dikenal', () {
    final String csv = CsvExporter.build(
      <Transaction>[_tx(categoryId: 'unknown-id', date: DateTime(2025, 1, 1))],
      <String, String>{},
    );

    expect(csv.contains('unknown-id'), isTrue);
  });

  test('build: mengutip nilai yang mengandung koma', () {
    final String csv = CsvExporter.build(
      <Transaction>[
        _tx(note: 'nasi, telur, sambal', date: DateTime(2025, 1, 1)),
      ],
      <String, String>{},
    );

    expect(csv.contains('"nasi, telur, sambal"'), isTrue);
  });

  test('build: meng-escape tanda kutip ganda', () {
    final String csv = CsvExporter.build(
      <Transaction>[_tx(note: 'bilang "halo"', date: DateTime(2025, 1, 1))],
      <String, String>{},
    );

    expect(csv.contains('"bilang ""halo"""'), isTrue);
  });

  test('build: nominal ditulis tanpa pemisah ribuan', () {
    final String csv = CsvExporter.build(
      <Transaction>[_tx(amount: 1250000, date: DateTime(2025, 1, 1))],
      <String, String>{},
    );

    expect(csv.contains('1250000'), isTrue);
  });
}
