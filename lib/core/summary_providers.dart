import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/insight_engine.dart';
import '../core/providers.dart';
import '../data/models.dart';

/// Ringkasan keuangan untuk bulan tertentu.
class MonthSummary {
  final int income;
  final int expense;
  final int balance;
  final int dailySafe;
  final int daysLeftInMonth;
  final int daysElapsedInMonth;

  const MonthSummary({
    required this.income,
    required this.expense,
    required this.balance,
    required this.dailySafe,
    required this.daysLeftInMonth,
    required this.daysElapsedInMonth,
  });

  double get percentUsed {
    if (income <= 0) return 0;
    return (expense / income).clamp(0, 1);
  }

  double get dailyBudgetBase {
    if (daysElapsedInMonth <= 0) return 0;
    return income / daysElapsedInMonth;
  }
}

/// Parameter bulan yang dipilih (untuk toggle bulan ini / bulan lalu).
class MonthKey {
  final int year;
  final int month;

  const MonthKey(this.year, this.month);

  @override
  bool operator ==(Object other) =>
      other is MonthKey && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);
}

/// State bulan yang dipilih di dashboard.
final StateProvider<MonthKey> selectedMonthProvider =
    StateProvider<MonthKey>((ref) {
  final DateTime now = DateTime.now();
  return MonthKey(now.year, now.month);
});

/// Ringkasan bulan terpilih, dihitung dari transaksi + kategori.
final Provider<MonthSummary> monthSummaryProvider = Provider<MonthSummary>((ref) {
  final MonthKey key = ref.watch(selectedMonthProvider);
  final AsyncValue<List<Transaction>> txAsync =
      ref.watch(allTransactionsProvider);

  return txAsync.maybeWhen(
    data: (List<Transaction> all) {
      final List<Transaction> monthTx = all
          .where((t) => t.date.year == key.year && t.date.month == key.month)
          .toList();

      int income = 0;
      int expense = 0;
      for (final Transaction t in monthTx) {
        if (t.type == 'income') {
          income += t.amount;
        } else {
          expense += t.amount;
        }
      }

      final DateTime now = DateTime.now();
      final int daysInMonth = DateTime(key.year, key.month + 1, 0).day;
      final bool isCurrentMonth =
          now.year == key.year && now.month == key.month;
      final int elapsed =
          isCurrentMonth ? now.day : daysInMonth;
      final int remaining =
          isCurrentMonth ? (daysInMonth - now.day + 1) : 0;

      final int balance = income - expense;
      // "Uang aman hari ini" = sisa saldo dibagi sisa hari.
      // Kalau saldo <= 0, tidak ada uang aman yang bisa dihitung.
      // CATATAN: jangan pakai clamp(0, balance) karena saat balance negatif
      // batas bawah lebih besar dari batas atas -> int.clamp melempar error.
      final int dailySafe;
      if (remaining > 0 && balance > 0) {
        dailySafe = (balance / remaining).floor().clamp(0, balance);
      } else {
        dailySafe = 0;
      }

      return MonthSummary(
        income: income,
        expense: expense,
        balance: balance,
        dailySafe: dailySafe,
        daysLeftInMonth: remaining,
        daysElapsedInMonth: elapsed,
      );
    },
    orElse: () => const MonthSummary(
      income: 0,
      expense: 0,
      balance: 0,
      dailySafe: 0,
      daysLeftInMonth: 0,
      daysElapsedInMonth: 1,
    ),
  );
});

/// Status pemakaian satu budget kategori.
class BudgetStatus {
  final Category category;
  final int limit; // budget bulanan
  final int spent; // pengeluaran kategori ini di bulan terpilih

  const BudgetStatus({
    required this.category,
    required this.limit,
    required this.spent,
  });

  /// Sisa budget (bisa negatif kalau sudah lewat limit).
  int get remaining => limit - spent;

  /// Rasio pemakaian 0.0 - dst. (bisa > 1.0 kalau over budget).
  double get ratio {
    if (limit <= 0) return 0;
    return spent / limit;
  }

  /// Persentase untuk ditampilkan (0 - 100+).
  int get percent => (ratio * 100).round();

  /// Warna dinamis: hijau <80%, oranye 80-100%, merah >100%.
  /// (Di UI dipetakan ke AppColors.)
  bool get isOver => spent > limit;
  bool get isWarning => !isOver && ratio >= 0.8;
}

/// Daftar status budget untuk bulan yang dipilih.
///
/// Hanya kategori yang punya budget (limit > 0) yang muncul.
final Provider<List<BudgetStatus>> budgetStatusProvider =
    Provider<List<BudgetStatus>>((ref) {
  final MonthKey key = ref.watch(selectedMonthProvider);
  final AsyncValue<List<Budget>> budgetAsync = ref.watch(allBudgetsProvider);
  final AsyncValue<List<Transaction>> txAsync =
      ref.watch(allTransactionsProvider);
  final AsyncValue<List<Category>> catAsync = ref.watch(categoriesProvider);

  final List<Budget> budgets = budgetAsync.maybeWhen(
    data: (List<Budget> b) => b
        .where((Budget e) => e.year == key.year && e.month == key.month)
        .toList(),
    orElse: () => const <Budget>[],
  );
  if (budgets.isEmpty) return const <BudgetStatus>[];

  final List<Transaction> tx = txAsync.maybeWhen(
    data: (List<Transaction> t) => t,
    orElse: () => const <Transaction>[],
  );
  final List<Category> cats = catAsync.maybeWhen(
    data: (List<Category> c) => c,
    orElse: () => const <Category>[],
  );

  // Total pengeluaran per kategori pada bulan terpilih.
  final Map<String, int> spentByCategory = <String, int>{};
  for (final Transaction t in tx) {
    if (t.type != 'expense') continue;
    if (t.date.year != key.year || t.date.month != key.month) continue;
    spentByCategory[t.categoryId] =
        (spentByCategory[t.categoryId] ?? 0) + t.amount;
  }

  final List<BudgetStatus> result = <BudgetStatus>[];
  for (final Budget b in budgets) {
    final Category? cat =
        cats.where((Category c) => c.id == b.categoryId).firstOrNull;
    if (cat == null) continue;
    result.add(
      BudgetStatus(
        category: cat,
        limit: b.amount,
        spent: spentByCategory[b.categoryId] ?? 0,
      ),
    );
  }

  // Yang paling kritis (rasio tertinggi) tampil lebih dulu.
  result.sort((BudgetStatus a, BudgetStatus b) => b.ratio.compareTo(a.ratio));
  return result;
});

/// Insight otomatis untuk dashboard.
///
/// Dihitung ulang setiap kali ringkasan bulan, status budget, atau daftar
/// transaksi berubah.
final Provider<List<Insight>> insightsProvider = Provider<List<Insight>>((ref) {
  final MonthSummary summary = ref.watch(monthSummaryProvider);
  final List<BudgetStatus> budgets = ref.watch(budgetStatusProvider);
  final MonthKey key = ref.watch(selectedMonthProvider);
  final List<Transaction> tx = ref.watch(allTransactionsProvider).maybeWhen(
        data: (List<Transaction> t) => t,
        orElse: () => const <Transaction>[],
      );

  return InsightEngine.generate(
    summary: summary,
    budgets: budgets,
    transactions: tx,
    key: key,
  );
});
