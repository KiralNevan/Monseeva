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
  static const String _idNamespace = 'https://monseeva.app';

  BudgetRepository(this.db);

  /// ID deterministik supaya budget yang sama di dua perangkat tidak
  /// menghasilkan dua baris berbeda saat sync.
  static String canonicalId(String categoryId, int year, int month) {
    return _uuid.v5(
      Namespace.url.value,
      '$_idNamespace/budget/$categoryId/$year-'
      '${month.toString().padLeft(2, '0')}',
    );
  }

  /// Ambil semua budget pada bulan tertentu.
  Future<List<BudgetRow>> byMonth(int year, int month) {
    return (db.select(db.budgets)
          ..where(
            (b) =>
                b.year.equals(year) &
                b.month.equals(month) &
                b.deletedAt.isNull(),
          )
          ..orderBy([(b) => OrderingTerm.asc(b.createdAt)]))
        .get();
  }

  /// Stream semua budget (semua bulan).
  Stream<List<BudgetRow>> watchAll() {
    return (db.select(db.budgets)
          ..where((b) => b.deletedAt.isNull())
          ..orderBy([(b) => OrderingTerm.asc(b.createdAt)]))
        .watch();
  }

  /// Stream semua budget pada bulan tertentu.
  Stream<List<BudgetRow>> watchByMonth(int year, int month) {
    return (db.select(db.budgets)
          ..where(
            (b) =>
                b.year.equals(year) &
                b.month.equals(month) &
                b.deletedAt.isNull(),
          )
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
          ..where(
            (b) =>
                b.categoryId.equals(categoryId) &
                b.year.equals(year) &
                b.month.equals(month) &
                b.deletedAt.isNull(),
          )
          ..limit(1))
        .getSingleOrNull();
  }

  Future<BudgetRow?> _findRawByCategory(
    String categoryId,
    int year,
    int month,
  ) {
    return (db.select(db.budgets)
          ..where(
            (b) =>
                b.categoryId.equals(categoryId) &
                b.year.equals(year) &
                b.month.equals(month),
          )
          ..limit(1))
        .getSingleOrNull();
  }

  /// Set (buat/ubah) budget kategori untuk satu bulan.
  ///
  /// Kalau `amount <= 0` maka budget dihapus (soft delete).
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

    final DateTime now = DateTime.now();
    final BudgetRow? existing =
        await _findRawByCategory(categoryId, year, month);
    if (existing != null) {
      await (db.update(db.budgets)..where((b) => b.id.equals(existing.id)))
          .write(
        BudgetsCompanion(
          amount: Value(amount),
          deletedAt: const Value(null),
          updatedAt: Value(now),
          syncStatus: const Value('local'),
        ),
      );
      return existing.id;
    }

    final String id = canonicalId(categoryId, year, month);
    await db.into(db.budgets).insert(
          BudgetsCompanion.insert(
            id: id,
            categoryId: categoryId,
            amount: amount,
            year: year,
            month: month,
            updatedAt: Value(now),
            syncStatus: const Value('local'),
          ),
        );
    return id;
  }

  /// Hapus budget kategori pada bulan tertentu (soft delete).
  Future<void> removeBudget(String categoryId, int year, int month) {
    final DateTime now = DateTime.now();
    return (db.update(db.budgets)
          ..where(
            (b) =>
                b.categoryId.equals(categoryId) &
                b.year.equals(year) &
                b.month.equals(month) &
                b.deletedAt.isNull(),
          ))
        .write(
      BudgetsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        syncStatus: const Value('pendingDelete'),
      ),
    );
  }

  /// Normalisasi ID budget lama (UUID acak) menjadi ID deterministik.
  ///
  /// Konflik natural key (kategori + bulan yang sama) digabung; data yang
  /// masih aktif dipertahankan.
  Future<void> normalizeBudgetIds() async {
    final List<BudgetRow> rows = await db.select(db.budgets).get();
    for (final BudgetRow row in rows) {
      final String canonical = canonicalId(row.categoryId, row.year, row.month);
      if (row.id == canonical) continue;

      final BudgetRow? existing = await (db.select(db.budgets)
            ..where((b) => b.id.equals(canonical)))
          .getSingleOrNull();
      if (existing != null) {
        if (existing.deletedAt != null && row.deletedAt == null) {
          await (db.update(db.budgets)..where((b) => b.id.equals(existing.id)))
              .write(
            BudgetsCompanion(
              amount: Value(row.amount),
              deletedAt: const Value(null),
              updatedAt: Value(DateTime.now()),
              syncStatus: const Value('local'),
            ),
          );
        }
        await (db.delete(db.budgets)..where((b) => b.id.equals(row.id))).go();
      } else {
        await (db.update(db.budgets)..where((b) => b.id.equals(row.id))).write(
          BudgetsCompanion(
            id: Value(canonical),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('local'),
          ),
        );
      }
    }
  }

  /// Semua baris budget (termasuk tombstone) untuk sync.
  Future<List<BudgetRow>> allForSync() {
    return db.select(db.budgets).get();
  }

  Future<void> upsertFromSync(BudgetsCompanion row) async {
    final String id = row.id.value;
    final String categoryId = row.categoryId.value;
    final int year = row.year.value;
    final int month = row.month.value;

    final BudgetRow? conflict = await (db.select(db.budgets)
          ..where(
            (b) =>
                b.categoryId.equals(categoryId) &
                b.year.equals(year) &
                b.month.equals(month) &
                b.id.equals(id).not(),
          ))
        .getSingleOrNull();
    if (conflict != null) {
      await (db.delete(db.budgets)..where((b) => b.id.equals(conflict.id)))
          .go();
    }
    await db.into(db.budgets).insertOnConflictUpdate(row);
  }
}
