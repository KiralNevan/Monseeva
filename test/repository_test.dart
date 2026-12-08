import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monseeva/data/database/app_database.dart';
import 'package:monseeva/data/repositories/budget_repository.dart';
import 'package:monseeva/data/repositories/category_repository.dart';
import 'package:monseeva/data/repositories/goal_repository.dart';
import 'package:monseeva/data/repositories/settings_repository.dart';
import 'package:monseeva/data/repositories/transaction_repository.dart';

void main() {
  late AppDatabase db;
  late CategoryRepository cats;
  late TransactionRepository tx;
  late BudgetRepository budgets;
  late GoalRepository goals;
  late SettingsRepository settings;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    cats = CategoryRepository(db);
    tx = TransactionRepository(db);
    budgets = BudgetRepository(db);
    goals = GoalRepository(db);
    settings = SettingsRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('seed default categories hanya sekali', () async {
    await cats.seedDefaultsIfEmpty();
    final List<CategoryRow> firstRows = await cats.all();
    await cats.seedDefaultsIfEmpty();
    final List<CategoryRow> secondRows = await cats.all();

    expect(firstRows.length, 10);
    expect(secondRows.length, 10);
    expect(
      firstRows.where((c) => c.type == 'income').single.name,
      'Uang Saku',
    );
  });

  test('kategori default memakai id deterministik', () async {
    await cats.seedDefaultsIfEmpty();
    final CategoryRow food =
        (await cats.all()).firstWhere((c) => c.name == 'Makan/Minum');
    expect(
      food.id,
      CategoryRepository.defaultCategoryId('makan-minum'),
    );

    final AppDatabase secondDb =
        AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(secondDb.close);
    final CategoryRepository secondCats = CategoryRepository(secondDb);
    await secondCats.seedDefaultsIfEmpty();
    final CategoryRow secondFood =
        (await secondCats.all()).firstWhere((c) => c.name == 'Makan/Minum');
    expect(secondFood.id, food.id);
  });

  test('normalisasi kategori default lama memindahkan transaksi', () async {
    const String oldId = 'old-food-id';
    await db.into(db.categories).insert(
          CategoriesCompanion.insert(
            id: oldId,
            name: 'Makan/Minum',
            icon: '🍜',
            color: '#F2B84B',
            isDefault: const Value(true),
          ),
        );
    await tx.create(
      type: 'expense',
      amount: 10000,
      categoryId: oldId,
      date: DateTime.now(),
    );

    await cats.normalizeDefaultCategoryIds();

    final String stableId = CategoryRepository.defaultCategoryId('makan-minum');
    final CategoryRow? stable = await (db.select(db.categories)
          ..where((c) => c.id.equals(stableId)))
        .getSingleOrNull();
    expect(stable, isNotNull);
    expect(stable!.name, 'Makan/Minum');
    expect((await tx.all()).single.categoryId, stableId);
    // Kategori lama tidak lagi dipakai.
    expect((await cats.all()).length, 1);
  });

  test('seed menambahkan kategori pemasukan untuk database lama', () async {
    await cats.create(
      name: 'Makan',
      icon: '🍜',
      color: '#F2B84B',
    );

    await cats.seedDefaultsIfEmpty();
    final List<CategoryRow> rows = await cats.all();
    expect(rows.length, 2);
    expect(
      rows.where((c) => c.type == 'income').single.name,
      'Uang Saku',
    );

    // Dipanggil lagi tidak boleh menduplikasi kategori pemasukan.
    await cats.seedDefaultsIfEmpty();
    expect((await cats.all()).length, 2);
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

  test('budget: removeBudget melakukan soft delete', () async {
    await cats.seedDefaultsIfEmpty();
    final CategoryRow cat = (await cats.all()).first;

    await budgets.setBudget(
      categoryId: cat.id,
      amount: 500000,
      year: 2026,
      month: 1,
    );
    await budgets.removeBudget(cat.id, 2026, 1);

    expect((await budgets.byMonth(2026, 1)), isEmpty);
    final List<BudgetRow> raw = await db.select(db.budgets).get();
    expect(raw.single.deletedAt, isNotNull);
    expect(raw.single.syncStatus, 'pendingDelete');
  });

  test('budget: id deterministik dan stabil setelah hapus', () async {
    await cats.seedDefaultsIfEmpty();
    final CategoryRow cat = (await cats.all()).first;

    await budgets.setBudget(
      categoryId: cat.id,
      amount: 100000,
      year: 2026,
      month: 2,
    );
    final BudgetRow first = (await db.select(db.budgets).get()).single;
    expect(
      first.id,
      BudgetRepository.canonicalId(cat.id, 2026, 2),
    );

    await budgets.removeBudget(cat.id, 2026, 2);
    await budgets.setBudget(
      categoryId: cat.id,
      amount: 200000,
      year: 2026,
      month: 2,
    );

    final BudgetRow second = (await db.select(db.budgets).get()).single;
    expect(second.id, first.id);
    expect(second.deletedAt, isNull);
    expect(second.amount, 200000);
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

  // === Goal ===

  test('goal: create menyimpan data & default', () async {
    await goals.create(name: 'Beli Laptop', targetAmount: 8000000);

    final List<GoalRow> all = await goals.all();
    expect(all.length, 1);
    expect(all.single.name, 'Beli Laptop');
    expect(all.single.targetAmount, 8000000);
    expect(all.single.savedAmount, 0);
    expect(all.single.icon, '🎯');
    expect(all.single.color, '#4C6FFF');
    expect(all.single.deletedAt, isNull);
  });

  test('goal: update mengubah nama & target', () async {
    final String id =
        await goals.create(name: 'Liburan', targetAmount: 1000000);

    await goals.update(id, name: 'Liburan Bali', targetAmount: 2000000);
    final GoalRow row = (await goals.all()).single;
    expect(row.name, 'Liburan Bali');
    expect(row.targetAmount, 2000000);
  });

  test('goal: update dengan clearDeadline menghapus tenggat', () async {
    final String id = await goals.create(
      name: 'Motor',
      targetAmount: 5000000,
      deadline: DateTime(2026, 1, 1),
    );
    expect((await goals.all()).single.deadline, isNotNull);

    await goals.update(id, clearDeadline: true);
    expect((await goals.all()).single.deadline, isNull);
  });

  test('goal: addToSaved menambah nominal terkumpul', () async {
    final String id = await goals.create(name: 'Nabung', targetAmount: 1000000);

    await goals.addToSaved(id, 250000);
    expect((await goals.all()).single.savedAmount, 250000);

    await goals.addToSaved(id, 100000);
    expect((await goals.all()).single.savedAmount, 350000);
  });

  test('goal: addToSaved tidak pernah negatif', () async {
    final String id = await goals.create(name: 'Nabung', targetAmount: 1000000);

    await goals.addToSaved(id, 50000);
    await goals.addToSaved(id, -999999);
    expect((await goals.all()).single.savedAmount, 0);
  });

  test('goal: delete menyembunyikan goal (soft delete)', () async {
    final String id = await goals.create(name: 'Hapus Aku', targetAmount: 1000);

    await goals.delete(id);
    expect(await goals.all(), isEmpty);
  });

  test('goal: watchAll mengirim update terbaru', () async {
    final String id = await goals.create(name: 'Stream', targetAmount: 1000);

    final Future<List<GoalRow>> first = goals.watchAll().first;
    expect((await first).single.id, id);

    await goals.addToSaved(id, 1000);
    final List<GoalRow> after = await goals.watchAll().first;
    expect(after.single.savedAmount, 1000);
  });

  // === Settings ===

  test('settings: set & get value', () async {
    expect(await settings.get(SettingsRepository.keyThemeMode), isNull);

    await settings.set(SettingsRepository.keyThemeMode, 'dark');
    expect(await settings.get(SettingsRepository.keyThemeMode), 'dark');
  });

  test('settings: set menimpa nilai lama', () async {
    await settings.set(SettingsRepository.keyThemeMode, 'light');
    await settings.set(SettingsRepository.keyThemeMode, 'dark');
    expect(await settings.get(SettingsRepository.keyThemeMode), 'dark');
  });

  test('settings: watch mengirim perubahan', () async {
    await settings.set(SettingsRepository.keyThemeMode, 'light');

    final Stream<String?> stream =
        settings.watch(SettingsRepository.keyThemeMode);
    expect(await stream.first, 'light');

    await settings.set(SettingsRepository.keyThemeMode, 'dark');
    expect(await stream.first, 'dark');
  });

  test('settings: clearAllData menghapus transaksi, budget & goal', () async {
    await cats.seedDefaultsIfEmpty();
    final CategoryRow cat = (await cats.all()).first;

    await tx.create(
      type: 'expense',
      amount: 15000,
      categoryId: cat.id,
      date: DateTime.now(),
    );
    await budgets.setBudget(
      categoryId: cat.id,
      amount: 500000,
      year: 2025,
      month: 1,
    );
    await goals.create(name: 'Goal', targetAmount: 1000000);

    expect((await tx.all()).length, 1);
    expect((await budgets.byMonth(2025, 1)).length, 1);
    expect((await goals.all()).length, 1);

    await settings.clearAllData();

    expect(await tx.all(), isEmpty);
    expect(await budgets.byMonth(2025, 1), isEmpty);
    expect(await goals.all(), isEmpty);
    // Kategori tidak ikut terhapus.
    expect((await cats.all()).length, 10);
  });
}
