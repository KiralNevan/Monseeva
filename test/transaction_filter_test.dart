import 'package:flutter_test/flutter_test.dart';
import 'package:monseeva/core/utils/transaction_filter.dart';
import 'package:monseeva/data/models.dart';

Transaction _tx({
  required String id,
  required DateTime date,
  String categoryId = 'c1',
  int amount = 1000,
}) {
  return Transaction(
    id: id,
    type: 'expense',
    amount: amount,
    categoryId: categoryId,
    note: id,
    date: date,
    createdAt: date,
  );
}

void main() {
  final DateTime jan = DateTime(2026, 1, 10, 12);
  final DateTime feb = DateTime(2026, 2, 10, 12);
  final List<Transaction> tx = <Transaction>[
    _tx(id: 'makan-jan', date: jan, categoryId: 'c1'),
    _tx(id: 'transport-jan', date: jan, categoryId: 'c2'),
    _tx(id: 'makan-feb', date: feb, categoryId: 'c1'),
  ];

  test('filter bulan hanya mengambil bulan yang dipilih', () {
    final List<Transaction> result = filterTransactions(
      tx,
      year: 2026,
      month: 2,
    );

    expect(result.map((Transaction t) => t.id), <String>['makan-feb']);
  });

  test('filter kategori hanya mengambil kategori yang dipilih', () {
    final List<Transaction> result = filterTransactions(
      tx,
      categoryId: 'c2',
    );

    expect(result.map((Transaction t) => t.id), <String>['transport-jan']);
  });

  test('filter bulan dan kategori digabung', () {
    final List<Transaction> result = filterTransactions(
      tx,
      year: 2026,
      month: 1,
      categoryId: 'c1',
    );

    expect(result.map((Transaction t) => t.id), <String>['makan-jan']);
  });

  test('tanpa filter mengembalikan semua transaksi', () {
    expect(filterTransactions(tx).length, 3);
  });

  test('availableMonths unik dan terbaru lebih dulu', () {
    final List<DateTime> months = availableMonths(tx);

    expect(months.length, 2);
    expect(months.first, DateTime(2026, 2));
    expect(months.last, DateTime(2026, 1));
  });

  test('monthKey memakai bulan dua digit', () {
    expect(monthKey(DateTime(2026, 1, 5)), '2026-01');
    expect(monthKey(DateTime(2026, 12, 5)), '2026-12');
  });
}
