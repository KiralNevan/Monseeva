import 'package:drift/drift.dart';

import '../database/app_database.dart';

/// Operasi database yang khusus dipakai proses sinkronisasi.
class SyncRepository {
  final AppDatabase db;

  SyncRepository(this.db);

  /// Tandai semua baris sudah sinkron setelah push berhasil.
  Future<void> markAllSynced() async {
    await db.transaction(() async {
      await db
          .update(db.categories)
          .write(const CategoriesCompanion(syncStatus: Value('synced')));
      await db
          .update(db.transactions)
          .write(const TransactionsCompanion(syncStatus: Value('synced')));
      await db
          .update(db.budgets)
          .write(const BudgetsCompanion(syncStatus: Value('synced')));
      await db
          .update(db.goals)
          .write(const GoalsCompanion(syncStatus: Value('synced')));
    });
  }
}
