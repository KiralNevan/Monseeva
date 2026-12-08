import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monseeva/data/database/app_database.dart';
import 'package:monseeva/data/repositories/backup_repository.dart';
import 'package:monseeva/data/repositories/budget_repository.dart';
import 'package:monseeva/data/repositories/category_repository.dart';
import 'package:monseeva/data/repositories/goal_repository.dart';
import 'package:monseeva/data/repositories/settings_repository.dart';
import 'package:monseeva/data/repositories/transaction_repository.dart';

void main() {
  late AppDatabase db;
  late BackupRepository backup;
  late CategoryRepository cats;
  late TransactionRepository tx;
  late BudgetRepository budgets;
  late GoalRepository goals;
  late SettingsRepository settings;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    backup = BackupRepository(db);
    cats = CategoryRepository(db);
    tx = TransactionRepository(db);
    budgets = BudgetRepository(db);
    goals = GoalRepository(db);
    settings = SettingsRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('export & import memulihkan seluruh data', () async {
    await cats.seedDefaultsIfEmpty();
    final List<CategoryRow> rows = await cats.all();
    final CategoryRow food =
        rows.firstWhere((CategoryRow c) => c.name == 'Makan/Minum');
    final CategoryRow allowance =
        rows.firstWhere((CategoryRow c) => c.type == 'income');
    await cats.archive(allowance.id);

    await tx.create(
      type: 'expense',
      amount: 25000,
      categoryId: food.id,
      date: DateTime(2026, 12, 8, 12, 30),
      note: 'seblak',
    );
    await budgets.setBudget(
      categoryId: food.id,
      amount: 500000,
      year: 2026,
      month: 12,
    );
    await goals.create(
      name: 'Beli Laptop',
      targetAmount: 8000000,
      savedAmount: 1500000,
    );
    await settings.set(SettingsRepository.keyThemeMode, 'dark');

    final Map<String, dynamic> data = await backup.exportData();
    expect(data['format'], BackupRepository.format);
    expect(data['version'], BackupRepository.formatVersion);

    final AppDatabase restoredDb =
        AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(restoredDb.close);

    final BackupRepository restoredBackup = BackupRepository(restoredDb);
    final CategoryRepository restoredCats = CategoryRepository(restoredDb);
    final TransactionRepository restoredTx = TransactionRepository(restoredDb);
    final BudgetRepository restoredBudgets = BudgetRepository(restoredDb);
    final GoalRepository restoredGoals = GoalRepository(restoredDb);
    final SettingsRepository restoredSettings = SettingsRepository(restoredDb);

    await restoredBackup.importData(data);

    // Semua kategori (termasuk yang diarsipkan) kembali.
    final List<CategoryRow> restoredRows =
        await restoredDb.select(restoredDb.categories).get();
    expect(restoredRows.length, 10);
    expect(
      restoredRows
          .where((CategoryRow c) => c.type == 'income')
          .single
          .isArchived,
      isTrue,
    );
    // Pilihan kategori aktif tidak menampilkan yang diarsipkan.
    expect((await restoredCats.all()).length, 9);

    final List<TransactionRow> restoredTransactions = await restoredTx.all();
    expect(restoredTransactions.length, 1);
    expect(restoredTransactions.single.amount, 25000);
    expect(restoredTransactions.single.note, 'seblak');
    expect(restoredTransactions.single.date, DateTime(2026, 12, 8, 12, 30));

    final List<BudgetRow> restoredBudgetRows =
        await restoredBudgets.byMonth(2026, 12);
    expect(restoredBudgetRows.single.amount, 500000);

    final List<GoalRow> restoredGoalRows = await restoredGoals.all();
    expect(restoredGoalRows.single.name, 'Beli Laptop');
    expect(restoredGoalRows.single.savedAmount, 1500000);

    expect(
      await restoredSettings.get(SettingsRepository.keyThemeMode),
      'dark',
    );
    // Restore tidak boleh membuat user mengulang onboarding.
    expect(
      await restoredSettings.get(SettingsRepository.keyOnboarded),
      'true',
    );
  });

  test('import mengganti data lama, bukan menggabungkan', () async {
    await cats.seedDefaultsIfEmpty();
    final CategoryRow cat = (await cats.all()).first;
    await tx.create(
      type: 'expense',
      amount: 10000,
      categoryId: cat.id,
      date: DateTime(2026, 1, 1),
    );
    final Map<String, dynamic> snapshot = await backup.exportData();

    await tx.create(
      type: 'expense',
      amount: 99000,
      categoryId: cat.id,
      date: DateTime(2026, 2, 2),
    );
    expect((await tx.all()).length, 2);

    await backup.importData(snapshot);
    expect((await tx.all()).length, 1);
    expect((await tx.all()).single.amount, 10000);
  });

  test('import menolak format yang tidak dikenal', () async {
    expect(
      () => backup.importData(<String, dynamic>{'format': 'lain'}),
      throwsA(isA<FormatException>()),
    );
  });

  test('import menolak versi backup yang lebih baru', () async {
    expect(
      () => backup.importData(<String, dynamic>{
        'format': BackupRepository.format,
        'version': 999,
      }),
      throwsA(isA<FormatException>()),
    );
  });
}
