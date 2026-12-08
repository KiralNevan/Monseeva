import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Kategori pengeluaran/pemasukan.
@DataClassName('CategoryRow')
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get icon => text()();
  TextColumn get color => text()();

  /// 'income' | 'expense'
  TextColumn get type => text().withDefault(const Constant('expense'))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  /// 'local' | 'synced' | 'pendingDelete'
  TextColumn get syncStatus => text().withDefault(const Constant('local'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Transaksi keuangan.
@DataClassName('TransactionRow')
class Transactions extends Table {
  TextColumn get id => text()();

  /// 'income' | 'expense'
  TextColumn get type => text()();

  /// Nominal dalam rupiah (selalu positif)
  IntColumn get amount => integer()();
  TextColumn get categoryId => text()();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get date => dateTime()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  /// 'local' | 'synced' | 'pendingDelete'
  TextColumn get syncStatus => text().withDefault(const Constant('local'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Budget bulanan per kategori.
///
/// Satu baris = limit satu kategori pada satu bulan tertentu (year, month).
/// Contoh: "makan maksimal Rp800.000 di Januari 2025".
@DataClassName('BudgetRow')
class Budgets extends Table {
  TextColumn get id => text()();
  TextColumn get categoryId => text()();

  /// Limit dalam rupiah (selalu positif).
  IntColumn get amount => integer()();

  /// Periode budget.
  IntColumn get year => integer()();
  IntColumn get month => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  /// 'local' | 'synced' | 'pendingDelete'
  TextColumn get syncStatus => text().withDefault(const Constant('local'))();

  @override
  Set<Column> get primaryKey => {id};

  /// Satu kategori hanya boleh punya satu budget per bulan.
  @override
  List<Set<Column>> get uniqueKeys => [
        {categoryId, year, month},
      ];
}

/// Key-value settings.
@DataClassName('SettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {key};
}

/// Target tabungan (goals), mis. "Beli laptop Rp8.000.000".
///
/// Satu baris = satu goal. Progres dihitung dari [savedAmount] / [targetAmount].
@DataClassName('GoalRow')
class Goals extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  /// Nominal target (selalu positif, dalam rupiah).
  IntColumn get targetAmount => integer()();

  /// Nominal yang sudah terkumpul (default 0).
  IntColumn get savedAmount => integer().withDefault(const Constant(0))();

  /// Tenggat opsional.
  DateTimeColumn get deadline => dateTime().nullable()();
  TextColumn get icon => text().withDefault(const Constant('🎯'))();
  TextColumn get color => text().withDefault(const Constant('#4C6FFF'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  /// 'local' | 'synced' | 'pendingDelete'
  TextColumn get syncStatus => text().withDefault(const Constant('local'))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Categories, Transactions, Budgets, AppSettings, Goals])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Constructor untuk testing (in-memory).
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, int from, int to) async {
          // v1 -> v2: tambah tabel Goals. Aditif, data lama tetap aman.
          if (from < 2) {
            await m.createTable(goals);
          }
          // v2 -> v3: kolom sinkronisasi. Aditif, data lama tetap aman.
          if (from < 3) {
            await m.addColumn(categories, categories.updatedAt);
            await m.addColumn(categories, categories.deletedAt);
            await m.addColumn(categories, categories.syncStatus);
            await m.addColumn(budgets, budgets.deletedAt);
            await m.addColumn(budgets, budgets.syncStatus);
          }
          // v3 -> v4: repair untuk database v3 dari build lain yang belum
          // punya kolom sync. Idempoten: kolom yang sudah ada dilewati.
          if (from < 4) {
            await _ensureColumn('categories', 'updated_at', 'INTEGER');
            await _ensureColumn('categories', 'deleted_at', 'INTEGER');
            await _ensureColumn(
              'categories',
              'sync_status',
              "TEXT NOT NULL DEFAULT 'local'",
            );
            await _ensureColumn('budgets', 'deleted_at', 'INTEGER');
            await _ensureColumn(
              'budgets',
              'sync_status',
              "TEXT NOT NULL DEFAULT 'local'",
            );
          }
        },
      );

  Future<void> _ensureColumn(
    String table,
    String column,
    String definition,
  ) async {
    final List<QueryRow> columns =
        await customSelect('PRAGMA table_info($table)').get();
    final bool exists = columns.any(
      (QueryRow row) => row.read<String>('name') == column,
    );
    if (exists) return;
    await customStatement('ALTER TABLE $table ADD COLUMN $column $definition');
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    // Pakai application support dir (AppData/Roaming/<app>) — BUKAN Documents.
    // Folder Documents bisa berada di OneDrive yang bikin SQLite gagal
    // membuka/membuat file (SqliteException code 14).
    final Directory dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    final File file = File(p.join(dir.path, 'monseeva.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
