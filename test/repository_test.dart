import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monseeva/data/database/app_database.dart';
import 'package:monseeva/data/repositories/budget_repository.dart';
import 'package:monseeva/data/repositories/category_repository.dart';
import 'package:monseeva/data/repositories/transaction_repository.dart';

void main() {
  late AppDatabase db;
  late CategoryRepository cats;
  late TransactionRepository tx;
  late BudgetRepository budgets;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    cats = CategoryRepository(db);
    tx = TransactionRepository(db);
    budgets = BudgetRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('seed default categories hanya sekali', () async {
    await cats.seedDefaultsIfEmpty();
    final int first = (await cats.all()).length;
    await cats.seedDefaultsIfEmpty();
    final int second = (await cats.all()).length;

    expect(first, 9);
    expect(second, 9);
  });

  test('create & read transaksi', () async {
    await cats.seedDefaultsIfEmpty();
    final List<CategoryRow> list = await cats.all();
    final CategoryRow food = list.firstWhere((c) => c.name == 'Makan/Minum');

    await tx.create(
      type: 'expense',
      amount: 25000,
      categoryId: food.id,
      date: DateTime.now(),
      note: 'seblak',
    );

    final List<TransactionRow> all = await tx.all();
    expect(all.length, 1);
    expect(all.first.amount, 25000);
    expect(all.first.note, 'seblak');
  });

  test('soft delete menyembunyikan transaksi', () async {
    await cats.seedDefaultsIfEmpty();
    final CategoryRow cat = (await cats.all()).first;

    final String id = await tx.create(
      type: 'expense',
      amount: 10000,
      categoryId: cat.id,
      date: DateTime.now(),
    );

    await tx.softDelete(id);
    final List<TransactionRow> all = await tx.all();
    expect(all, isEmpty);
  });

  test('update transaksi mengubah nominal', () async {
    await cats.seedDefaultsIfEmpty();
    final CategoryRow cat = (await cats.all()).first;

    final String id = await tx.create(
      type: 'expense',
      amount: 10000,
      categoryId: cat.id,
      date: DateTime.now(),
    );

    await tx.update(
      id: id,
      type: 'expense',
      amount: 30000,
      categoryId: cat.id,
      date: DateTime.now(),
    );

    final List<TransactionRow> all = await tx.all();
    expect(all.first.amount, 30000);
  });

  // === Budget ===

  test('budget: set baru lalu update menimpa nominal', () async {
    await cats.seedDefaultsIfEmpty();
    final CategoryRow cat = (await cats.all()).first;

    await budgets.setBudget(
      categoryId: cat.id,
      amount: 500000,
      year: 2025,
      month: 1,
    );
    List<BudgetRow> list = await budgets.byMonth(2025, 1);
    expect(list.length, 1);
    expect(list.first.amount, 500000);

    // Set ulang kategori & bulan yang sama -> harus update, bukan duplikat.
    await budgets.setBudget(
      categoryId: cat.id,
      amount: 800000,
      year: 2025,
      month: 1,
    );
    list = await budgets.byMonth(2025, 1);
    expect(list.length, 1);
    expect(list.first.amount, 800000);
  });

  test('budget: terpisah per bulan', () async {
    await cats.seedDefaultsIfEmpty();
    final CategoryRow cat = (await cats.all()).first;

    await budgets.setBudget(
      categoryId: cat.id,
      amount: 500000,
      year: 2025,
      month: 1,
    );
    await budgets.setBudget(
      categoryId: cat.id,
      amount: 700000,
      year: 2025,
      month: 2,
    );

    expect((await budgets.byMonth(2025, 1)).single.amount, 500000);
    expect((await budgets.byMonth(2025, 2)).single.amount, 700000);
  });

  test('budget: amount <= 0 menghapus budget', () async {
    await cats.seedDefaultsIfEmpty();
    final CategoryRow cat = (await cats.all()).first;

    await budgets.setBudget(
      categoryId: cat.id,
      amount: 500000,
      year: 2025,
      month: 1,
    );
    expect((await budgets.byMonth(2025, 1)).length, 1);

    await budgets.setBudget(
      categoryId: cat.id,
      amount: 0,
      year: 2025,
      month: 1,
    );
    expect((await budgets.byMonth(2025, 1)), isEmpty);
  });

  test('budget: removeBudget menghapus baris spesifik', () async {
    await cats.seedDefaultsIfEmpty();
    final List<CategoryRow> list = await cats.all();

    await budgets.setBudget(
      categoryId: list[0].id,
      amount: 100000,
      year: 2025,
      month: 1,
    );
    await budgets.setBudget(
      categoryId: list[1].id,
      amount: 200000,
      year: 2025,
      month: 1,
    );
    expect((await budgets.byMonth(2025, 1)).length, 2);

    await budgets.removeBudget(list[0].id, 2025, 1);
    final List<BudgetRow> remaining = await budgets.byMonth(2025, 1);
    expect(remaining.length, 1);
    expect(remaining.single.categoryId, list[1].id);
  });
}
