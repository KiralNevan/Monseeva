import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';

/// Repository transaksi - semua akses data transaksi lewat sini.
class TransactionRepository {
  final AppDatabase db;
  static const Uuid _uuid = Uuid();

  TransactionRepository(this.db);

  // === CREATE ===

  Future<String> create({
    required String type,
    required int amount,
    required String categoryId,
    required DateTime date,
    String note = '',
  }) async {
    final String id = _uuid.v4();
    await db.into(db.transactions).insert(
          TransactionsCompanion.insert(
            id: id,
            type: type,
            amount: amount,
            categoryId: categoryId,
            date: date,
            note: Value(note),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('local'),
          ),
        );
    return id;
  }

  // === READ ===

  Future<List<TransactionRow>> byMonth(int year, int month) {
    final DateTime start = DateTime(year, month, 1);
    final DateTime end = DateTime(year, month + 1, 1);
    return (db.select(db.transactions)
          ..where(
            (t) =>
                t.deletedAt.isNull() &
                t.date.isBiggerOrEqualValue(start) &
                t.date.isSmallerThanValue(end),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
  }

  Future<List<TransactionRow>> all() {
    return (db.select(db.transactions)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
  }

  Stream<List<TransactionRow>> watchByMonth(int year, int month) {
    final DateTime start = DateTime(year, month, 1);
    final DateTime end = DateTime(year, month + 1, 1);
    return (db.select(db.transactions)
          ..where(
            (t) =>
                t.deletedAt.isNull() &
                t.date.isBiggerOrEqualValue(start) &
                t.date.isSmallerThanValue(end),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch();
  }

  Stream<List<TransactionRow>> watchAll() {
    return (db.select(db.transactions)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch();
  }

  // === UPDATE ===

  Future<void> update({
    required String id,
    required String type,
    required int amount,
    required String categoryId,
    required DateTime date,
    String note = '',
  }) {
    return (db.update(db.transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(
        type: Value(type),
        amount: Value(amount),
        categoryId: Value(categoryId),
        date: Value(date),
        note: Value(note),
        updatedAt: Value(DateTime.now()),
        deletedAt: const Value(null),
        syncStatus: const Value('local'),
      ),
    );
  }

  // === DELETE (soft delete) ===

  Future<void> softDelete(String id) {
    final DateTime now = DateTime.now();
    return (db.update(db.transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        syncStatus: const Value('pendingDelete'),
      ),
    );
  }

  /// Semua baris transaksi (termasuk tombstone) untuk sync.
  Future<List<TransactionRow>> allForSync() {
    return db.select(db.transactions).get();
  }

  Future<void> upsertFromSync(TransactionsCompanion row) {
    return db.into(db.transactions).insertOnConflictUpdate(row);
  }
}
