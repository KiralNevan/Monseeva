import 'package:drift/drift.dart';

import '../database/app_database.dart';

/// Repository untuk pengaturan aplikasi (tabel AppSettings, key-value).
class SettingsRepository {
  final AppDatabase db;

  SettingsRepository(this.db);

  /// Kunci pengaturan yang dipakai aplikasi.
  static const String keyThemeMode = 'theme_mode';
  static const String keyOnboarded = 'onboarded';
  static const String keySyncUserId = 'sync_user_id';
  static const String keyLastSyncAt = 'last_sync_at';

  /// Ambil nilai (null kalau belum pernah diset).
  Future<String?> get(String key) async {
    final SettingRow? row = await (db.select(db.appSettings)
          ..where((s) => s.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  /// Simpan / timpa nilai.
  Future<void> set(String key, String value) async {
    await db.into(db.appSettings).insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            key: key,
            value: value,
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  /// Stream nilai pengaturan tertentu.
  Stream<String?> watch(String key) {
    return (db.select(db.appSettings)..where((s) => s.key.equals(key)))
        .watchSingleOrNull()
        .map((SettingRow? row) => row?.value);
  }

  /// Hapus semua transaksi & budget & goals (soft delete massal).
  ///
  /// Dipakai oleh tombol "Hapus semua data" di layar Pengaturan.
  Future<void> clearAllData() async {
    final DateTime now = DateTime.now();
    await db.transaction(() async {
      await (db.update(db.transactions)..where((t) => t.deletedAt.isNull()))
          .write(
        TransactionsCompanion(
          deletedAt: Value(now),
          syncStatus: const Value('pendingDelete'),
          updatedAt: Value(now),
        ),
      );
      await db.delete(db.budgets).go();
      await (db.update(db.goals)..where((g) => g.deletedAt.isNull())).write(
        GoalsCompanion(
          deletedAt: Value(now),
          syncStatus: const Value('pendingDelete'),
          updatedAt: Value(now),
        ),
      );
    });
  }

  /// Hapus seluruh data lokal, termasuk kategori & settings.
  ///
  /// Dipakai saat user menghapus akun: setelah data cloud dihapus, perangkat
  /// tidak boleh menyisakan salinan data lama.
  Future<void> clearAllLocalData() async {
    await db.transaction(() async {
      await db.delete(db.transactions).go();
      await db.delete(db.budgets).go();
      await db.delete(db.goals).go();
      await db.delete(db.categories).go();
      await db.delete(db.appSettings).go();
    });
  }
}
