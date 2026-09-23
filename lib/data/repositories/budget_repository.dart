import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';

/// Repository budget - semua akses data budget lewat sini.
///
/// Satu kategori bisa punya satu budget untuk tiap bulan (year + month).
/// Menyimpan budget yang sudah ada akan menimpa (upsert) nilainya.
class BudgetRepository {
  final AppDatabase db;
  static const Uuid _uuid = Uuid();

  BudgetRepository(this.db);

  /// Ambil semua budget pada bulan tertentu.
  Future<List<BudgetRow>> byMonth(int year, int month) {
    return (db.select(db.budgets)
          ..where((b) => b.year.equals(year) & b.month.equals(month))
          ..orderBy([(b) => OrderingTerm.asc(b.createdAt)]))
        .get();
  }

  /// Stream semua budget (semua bulan). UI memfilter sendiri per bulan
  /// supaya cukup satu subscription yang dibagi ke dashboard & layar budget.
  Stream<List<BudgetRow>> watchAll() {
    return (db.select(db.budgets)
          ..orderBy([(b) => OrderingTerm.asc(b.createdAt)]))
        .watch();
  }

  /// Stream semua budget pada bulan tertentu.
  Stream<List<BudgetRow>> watchByMonth(int year, int month) {
    return (db.select(db.budgets)
          ..where((b) => b.year.equals(year) & b.month.equals(month))
          ..orderBy([(b) => OrderingTerm.asc(b.createdAt)]))
        .watch();
  }

  /// Ambil budget satu kategori pada bulan tertentu (null kalau belum ada).
  Future<BudgetRow?> findByCategory(
    String categoryId,
    int year,
    int month,
  ) {
    return (db.select(db.budgets)
          ..where((b) =>
              b.categoryId.equals(categoryId) &
              b.year.equals(year) &
              b.month.equals(month),)
          ..limit(1))
        .getSingleOrNull();
  }

  /// Set (buat/ubah) budget kategori untuk satu bulan.
  ///
  /// Kalau `amount <= 0` maka budget dihapus (dianggap "tanpa limit").
  /// Mengembalikan id budget, atau null kalau dihapus.
  Future<String?> setBudget({
    required String categoryId,
    required int amount,
    required int year,
    required int month,
  }) async {
    if (amount <= 0) {
      await removeBudget(categoryId, year, month);
      return null;
    }

    final BudgetRow? existing = await findByCategory(categoryId, year, month);
    if (existing != null) {
      await (db.update(db.budgets)..where((b) => b.id.equals(existing.id)))
          .write(
        BudgetsCompanion(
          amount: Value(amount),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return existing.id;
    }

    final String id = _uuid.v4();
    await db.into(db.budgets).insert(
          BudgetsCompanion.insert(
            id: id,
            categoryId: categoryId,
            amount: amount,
            year: year,
            month: month,
          ),
        );
    return id;
  }

  /// Hapus budget kategori pada bulan tertentu.
  Future<void> removeBudget(String categoryId, int year, int month) {
    return (db.delete(db.budgets)
          ..where((b) =>
              b.categoryId.equals(categoryId) &
              b.year.equals(year) &
              b.month.equals(month),))
        .go();
  }
}
