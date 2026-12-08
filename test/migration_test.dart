import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monseeva/data/database/app_database.dart';
import 'package:monseeva/data/repositories/budget_repository.dart';
import 'package:monseeva/data/repositories/category_repository.dart';
import 'package:monseeva/data/repositories/goal_repository.dart';
import 'package:monseeva/data/repositories/transaction_repository.dart';

/// Migrasi v1 -> v4 harus menambah tabel goals + kolom sync tanpa
/// menghilangkan data lama.
///
/// Kita simulasikan DB versi 1 (schema lama tanpa goals/kolom sync) lalu
/// membuka [AppDatabase] di atasnya; onUpgrade harus menjalankan semua
/// langkah migrasi.
void main() {
  test('migrasi v1 -> v4 menambah goals & kolom sync', () async {
    final QueryExecutor executor = NativeDatabase.memory(
      setup: (database) {
        // Replika schema v1: categories, transactions, budgets, app_settings.
        database.execute('''
          CREATE TABLE categories (
            id TEXT NOT NULL PRIMARY KEY,
            name TEXT NOT NULL,
            icon TEXT NOT NULL,
            color TEXT NOT NULL,
            type TEXT NOT NULL DEFAULT 'expense',
            is_default INTEGER NOT NULL DEFAULT 0,
            is_archived INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now'))
          )
        ''');
        database.execute('''
          CREATE TABLE transactions (
            id TEXT NOT NULL PRIMARY KEY,
            type TEXT NOT NULL,
            amount INTEGER NOT NULL,
            category_id TEXT NOT NULL,
            note TEXT NOT NULL DEFAULT '',
            date INTEGER NOT NULL,
            created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now')),
            updated_at INTEGER,
            deleted_at INTEGER,
            sync_status TEXT NOT NULL DEFAULT 'local'
          )
        ''');
        database.execute('''
          CREATE TABLE budgets (
            id TEXT NOT NULL PRIMARY KEY,
            category_id TEXT NOT NULL,
            amount INTEGER NOT NULL,
            year INTEGER NOT NULL,
            month INTEGER NOT NULL,
            created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now')),
            updated_at INTEGER,
            UNIQUE (category_id, year, month)
          )
        ''');
        database.execute('''
          CREATE TABLE app_settings (
            key TEXT NOT NULL PRIMARY KEY,
            value TEXT NOT NULL,
            updated_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now'))
          )
        ''');
        // Seed satu kategori & satu transaksi sebagai "data lama".
        database.execute(
          'INSERT INTO categories (id, name, icon, color, type) '
          "VALUES ('c1', 'Makan/Minum', '🍜', '#FF0000', 'expense')",
        );
        database.execute(
          'INSERT INTO transactions (id, type, amount, category_id, note, date) '
          "VALUES ('t1', 'expense', 25000, 'c1', 'seblak', 1735689600000)",
        );
        database.execute('PRAGMA user_version = 1');
      },
    );

    // Buka DB dengan versi 2 -> trigger onUpgrade (createTable goals).
    final AppDatabase migrated = AppDatabase.forTesting(executor);

    // Data lama tetap ada.
    final List<TransactionRow> oldTx =
        await TransactionRepository(migrated).all();
    expect(oldTx.length, 1);
    expect(oldTx.single.amount, 25000);

    // Kolom sync baru terisi default.
    final List<CategoryRow> oldCategories =
        await CategoryRepository(migrated).all();
    expect(oldCategories.single.syncStatus, 'local');

    final BudgetRepository budgets = BudgetRepository(migrated);
    await budgets.setBudget(
      categoryId: 'c1',
      amount: 100000,
      year: 2026,
      month: 1,
    );
    expect((await budgets.byMonth(2026, 1)).single.syncStatus, 'local');

    // Tabel goals sudah ada & bisa dipakai.
    final GoalRepository goals = GoalRepository(migrated);
    await goals.create(name: 'Laptop', targetAmount: 8000000);
    final List<GoalRow> created = await goals.all();
    expect(created.length, 1);
    expect(created.single.name, 'Laptop');

    await migrated.close();
  });

  test('migrasi v3 dari build lain menambahkan kolom sync yang hilang',
      () async {
    final QueryExecutor executor = NativeDatabase.memory(
      setup: (database) {
        // Schema v3 "asing": punya accounts/transfer_account_id, tetapi
        // categories & budgets belum punya kolom sync.
        database.execute('''
          CREATE TABLE categories (
            id TEXT NOT NULL PRIMARY KEY,
            name TEXT NOT NULL,
            icon TEXT NOT NULL,
            color TEXT NOT NULL,
            type TEXT NOT NULL DEFAULT 'expense',
            is_default INTEGER NOT NULL DEFAULT 0,
            is_archived INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now'))
          )
        ''');
        database.execute('''
          CREATE TABLE budgets (
            id TEXT NOT NULL PRIMARY KEY,
            category_id TEXT NOT NULL,
            amount INTEGER NOT NULL,
            year INTEGER NOT NULL,
            month INTEGER NOT NULL,
            created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now')),
            updated_at INTEGER,
            UNIQUE (category_id, year, month)
          )
        ''');
        database.execute('''
          CREATE TABLE transactions (
            id TEXT NOT NULL PRIMARY KEY,
            type TEXT NOT NULL,
            amount INTEGER NOT NULL,
            category_id TEXT NOT NULL,
            note TEXT NOT NULL DEFAULT '',
            date INTEGER NOT NULL,
            created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now')),
            updated_at INTEGER,
            deleted_at INTEGER,
            sync_status TEXT NOT NULL DEFAULT 'local',
            account_id TEXT,
            transfer_account_id TEXT
          )
        ''');
        database.execute('''
          CREATE TABLE goals (
            id TEXT NOT NULL PRIMARY KEY,
            name TEXT NOT NULL,
            target_amount INTEGER NOT NULL,
            saved_amount INTEGER NOT NULL DEFAULT 0,
            deadline INTEGER,
            icon TEXT NOT NULL DEFAULT '🎯',
            color TEXT NOT NULL DEFAULT '#4C6FFF',
            created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now')),
            updated_at INTEGER,
            deleted_at INTEGER,
            sync_status TEXT NOT NULL DEFAULT 'local'
          )
        ''');
        database.execute('''
          CREATE TABLE app_settings (
            key TEXT NOT NULL PRIMARY KEY,
            value TEXT NOT NULL,
            updated_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now'))
          )
        ''');
        database.execute('''
          CREATE TABLE accounts (
            id TEXT NOT NULL PRIMARY KEY,
            name TEXT NOT NULL
          )
        ''');
        database.execute(
          'INSERT INTO categories (id, name, icon, color) '
          "VALUES ('c1', 'Makan/Minum', '🍜', '#FF0000')",
        );
        database.execute(
          'INSERT INTO transactions (id, type, amount, category_id, date) '
          "VALUES ('t1', 'expense', 25000, 'c1', 1735689600000)",
        );
        database.execute('PRAGMA user_version = 3');
      },
    );

    final AppDatabase migrated = AppDatabase.forTesting(executor);
    addTearDown(migrated.close);

    final List<CategoryRow> categories =
        await CategoryRepository(migrated).all();
    expect(categories.single.name, 'Makan/Minum');

    final List<TransactionRow> transactions =
        await TransactionRepository(migrated).all();
    expect(transactions.single.amount, 25000);

    // Kolom sync yang hilang sudah ditambahkan & bisa dipakai.
    await migrated.into(migrated.budgets).insert(
          BudgetsCompanion.insert(
            id: 'b1',
            categoryId: 'c1',
            amount: 100000,
            year: 2026,
            month: 1,
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('local'),
          ),
        );
    expect(
      (await BudgetRepository(migrated).byMonth(2026, 1)).single.amount,
      100000,
    );
  });
}
