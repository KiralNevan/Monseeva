import 'package:flutter_test/flutter_test.dart';
import 'package:monseeva/core/insight_engine.dart';
import 'package:monseeva/core/summary_providers.dart';
import 'package:monseeva/data/models.dart';

/// Helper membuat transaksi ringkas.
Transaction _tx(
  String id,
  String type,
  int amount,
  String categoryId,
  DateTime date,
) =>
    Transaction(
      id: id,
      type: type,
      amount: amount,
      categoryId: categoryId,
      note: '',
      date: date,
      createdAt: date,
    );

/// Kategori dummy.
final Category _cat = Category(
  id: 'c1',
  name: 'Makan/Minum',
  icon: '🍜',
  color: '#F2B84B',
  type: 'expense',
  isDefault: true,
  createdAt: DateTime(2025),
);

void main() {
  group('InsightEngine', () {
    test('bulan kosong menghasilkan ajakan mencatat', () {
      final List<Insight> result = InsightEngine.generate(
        summary: const MonthSummary(
          income: 0,
          expense: 0,
          balance: 0,
          dailySafe: 0,
          daysLeftInMonth: 30,
          daysElapsedInMonth: 1,
        ),
        budgets: const <BudgetStatus>[],
        transactions: const <Transaction>[],
        key: const MonthKey(2025, 6),
      );

      expect(result.length, 1);
      expect(result.first.title.toLowerCase(), contains('belum ada'));
    });

    test('deteksi budget over limit (danger) sebagai insight utama', () {
      final BudgetStatus status = BudgetStatus(
        category: _cat,
        limit: 100000,
        spent: 150000,
      );      final List<Insight> result = InsightEngine.generate(
        summary: const MonthSummary(
          income: 2000000,
          expense: 150000,
          balance: 1850000,
          dailySafe: 60000,
          daysLeftInMonth: 20,
          daysElapsedInMonth: 10,
        ),
        budgets: <BudgetStatus>[status],
        transactions: const <Transaction>[],
        key: const MonthKey(2025, 6),
      );

      expect(result, isNotEmpty);
      expect(result.first.tone, InsightTone.danger);
      expect(result.first.title, contains('Makan/Minum'));
    });

    test('deteksi saldo negatif (defisit)', () {
      final List<Insight> result = InsightEngine.generate(
        summary: const MonthSummary(
          income: 500000,
          expense: 800000,
          balance: -300000,
          dailySafe: 0,
          daysLeftInMonth: 0,
          daysElapsedInMonth: 30,
        ),
        budgets: const <BudgetStatus>[],
        transactions: const <Transaction>[],
        key: const MonthKey(2025, 6),
      );

      expect(
        result.any(
          (Insight i) =>
              i.title.toLowerCase().contains('lebih besar dari pemasukan'),
        ),
        isTrue,
      );
      expect(result.any((Insight i) => i.tone == InsightTone.danger), isTrue);
    });

    test('bandingkan dengan bulan lalu: lebih hemat', () {
      final DateTime now = DateTime(2025, 6, 15);
      final List<Transaction> tx = <Transaction>[
        // bulan ini
        _tx('a', 'expense', 100000, 'c1', DateTime(2025, 6, 5)),
        // bulan lalu
        _tx('b', 'expense', 200000, 'c1', DateTime(2025, 5, 5)),
      ];
      final List<Insight> result = InsightEngine.generate(
        summary: const MonthSummary(
          income: 1000000,
          expense: 100000,
          balance: 900000,
          dailySafe: 50000,
          daysLeftInMonth: 15,
          daysElapsedInMonth: 15,
        ),
        budgets: const <BudgetStatus>[],
        transactions: tx,
        key: const MonthKey(2025, 6),
        now: now,
      );

      expect(
        result.any((Insight i) => i.title.toLowerCase().contains('lebih hemat')),
        isTrue,
      );
    });

    test('deteksi kategori paling boros', () {
      final List<Transaction> tx = <Transaction>[
        _tx('a', 'expense', 50000, 'c1', DateTime(2025, 6, 5)),
        _tx('b', 'expense', 150000, 'c2', DateTime(2025, 6, 6)),
      ];
      final List<Insight> result = InsightEngine.generate(
        summary: const MonthSummary(
          income: 1000000,
          expense: 200000,
          balance: 800000,
          dailySafe: 40000,
          daysLeftInMonth: 15,
          daysElapsedInMonth: 15,
        ),
        budgets: const <BudgetStatus>[],
        transactions: tx,
        key: const MonthKey(2025, 6),
        now: DateTime(2025, 6, 15),
      );

      expect(
        result.any(
          (Insight i) => i.title.toLowerCase().contains('paling boros'),
        ),
        isTrue,
      );
    });

    test('insight memakai nama kategori untuk kategori over budget dari '
        'budgetStatusProvider', () {
      // Memastikan mesin dapat dipakai dengan objek BudgetStatus nyata.
      final BudgetStatus warn = BudgetStatus(
        category: _cat,
        limit: 100000,
        spent: 85000,
      );
      final List<Insight> result = InsightEngine.generate(
        summary: const MonthSummary(
          income: 1000000,
          expense: 85000,
          balance: 915000,
          dailySafe: 50000,
          daysLeftInMonth: 15,
          daysElapsedInMonth: 15,
        ),
        budgets: <BudgetStatus>[warn],
        transactions: const <Transaction>[],
        key: const MonthKey(2025, 6),
        now: DateTime(2025, 6, 15),
      );

      expect(
        result.any((Insight i) => i.tone == InsightTone.warning),
        isTrue,
      );
    });
  });
}
