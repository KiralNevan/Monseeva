import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';

/// Repository goals (target tabungan) - semua akses data goals lewat sini.
class GoalRepository {
  final AppDatabase db;
  static const Uuid _uuid = Uuid();

  GoalRepository(this.db);

  /// Stream semua goal yang belum dihapus, terbaru dulu.
  Stream<List<GoalRow>> watchAll() {
    return (db.select(db.goals)
          ..where((g) => g.deletedAt.isNull())
          ..orderBy([(g) => OrderingTerm.desc(g.createdAt)]))
        .watch();
  }

  /// Ambil semua goal (bukan stream).
  Future<List<GoalRow>> all() {
    return (db.select(db.goals)
          ..where((g) => g.deletedAt.isNull())
          ..orderBy([(g) => OrderingTerm.desc(g.createdAt)]))
        .get();
  }

  /// Buat goal baru, mengembalikan id-nya.
  Future<String> create({
    required String name,
    required int targetAmount,
    int savedAmount = 0,
    DateTime? deadline,
    String icon = '🎯',
    String color = '#4C6FFF',
  }) async {
    final String id = _uuid.v4();
    await db.into(db.goals).insert(
          GoalsCompanion.insert(
            id: id,
            name: name,
            targetAmount: targetAmount,
            savedAmount: Value(savedAmount),
            deadline: Value(deadline),
            icon: Value(icon),
            color: Value(color),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('local'),
          ),
        );
    return id;
  }

  /// Update field goal (partial).
  Future<void> update(
    String id, {
    String? name,
    int? targetAmount,
    int? savedAmount,
    DateTime? deadline,
    bool clearDeadline = false,
    String? icon,
    String? color,
  }) {
    return (db.update(db.goals)..where((g) => g.id.equals(id))).write(
      GoalsCompanion(
        name: name == null ? const Value.absent() : Value(name),
        targetAmount:
            targetAmount == null ? const Value.absent() : Value(targetAmount),
        savedAmount:
            savedAmount == null ? const Value.absent() : Value(savedAmount),
        deadline: clearDeadline
            ? const Value(null)
            : (deadline == null ? const Value.absent() : Value(deadline)),
        icon: icon == null ? const Value.absent() : Value(icon),
        color: color == null ? const Value.absent() : Value(color),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('local'),
      ),
    );
  }

  /// Tambah/kurangi nominal yang sudah terkumpul (tidak pernah negatif).
  Future<void> addToSaved(String id, int delta) async {
    final GoalRow? row = await (db.select(db.goals)
          ..where((g) => g.id.equals(id)))
        .getSingleOrNull();
    if (row == null) return;
    final int next = row.savedAmount + delta;
    await (db.update(db.goals)..where((g) => g.id.equals(id))).write(
      GoalsCompanion(
        savedAmount: Value(next < 0 ? 0 : next),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('local'),
      ),
    );
  }

  /// Hapus goal (soft delete: isi deletedAt + syncStatus).
  Future<void> delete(String id) {
    return (db.update(db.goals)..where((g) => g.id.equals(id))).write(
      GoalsCompanion(
        deletedAt: Value(DateTime.now()),
        syncStatus: const Value('pendingDelete'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Semua baris goal (termasuk tombstone) untuk sync.
  Future<List<GoalRow>> allForSync() {
    return db.select(db.goals).get();
  }

  Future<void> upsertFromSync(GoalsCompanion row) {
    return db.into(db.goals).insertOnConflictUpdate(row);
  }
}
