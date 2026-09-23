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

@DriftDatabase(tables: [Categories, Transactions, Budgets, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Constructor untuk testing (in-memory).
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
      );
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
