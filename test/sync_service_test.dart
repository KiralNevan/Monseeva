import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monseeva/core/backend/sync_service.dart';
import 'package:monseeva/data/database/app_database.dart';
import 'package:monseeva/data/repositories/budget_repository.dart';
import 'package:monseeva/data/repositories/category_repository.dart';
import 'package:monseeva/data/repositories/settings_repository.dart';
import 'package:monseeva/data/repositories/transaction_repository.dart';

class FakeSyncApi implements SyncApi {
  final Map<String, Map<String, Map<String, dynamic>>> tables =
      <String, Map<String, Map<String, dynamic>>>{
    'categories': <String, Map<String, dynamic>>{},
    'transactions': <String, Map<String, dynamic>>{},
    'budgets': <String, Map<String, dynamic>>{},
    'goals': <String, Map<String, dynamic>>{},
  };

  List<Map<String, dynamic>> _rows(String table) {
    return tables[table]!
        .values
        .map((Map<String, dynamic> row) => Map<String, dynamic>.from(row))
        .toList();
  }

  void put(String table, Map<String, dynamic> row) {
    tables[table]![row['id'] as String] = Map<String, dynamic>.from(row);
  }

  void _upsert(String table, List<Map<String, dynamic>> rows) {
    for (final Map<String, dynamic> row in rows) {
      put(table, row);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> fetchCategories() async =>
      _rows('categories');

  @override
  Future<List<Map<String, dynamic>>> fetchTransactions() async =>
      _rows('transactions');

  @override
  Future<List<Map<String, dynamic>>> fetchBudgets() async => _rows('budgets');

  @override
  Future<List<Map<String, dynamic>>> fetchGoals() async => _rows('goals');

  @override
  Future<void> upsertCategories(List<Map<String, dynamic>> rows) async {
    _upsert('categories', rows);
  }

  @override
  Future<void> upsertTransactions(List<Map<String, dynamic>> rows) async {
    _upsert('transactions', rows);
  }

  @override
  Future<void> upsertBudgets(List<Map<String, dynamic>> rows) async {
    _upsert('budgets', rows);
  }

  @override
  Future<void> upsertGoals(List<Map<String, dynamic>> rows) async {
    _upsert('goals', rows);
  }
}

class _Device {
  _Device() : db = AppDatabase.forTesting(NativeDatabase.memory());

  final AppDatabase db;
  late final SettingsRepository settings = SettingsRepository(db);
  late final CategoryRepository categories = CategoryRepository(db);
  late final TransactionRepository transactions = TransactionRepository(db);
  late final BudgetRepository budgets = BudgetRepository(db);

  Future<void> init() async {
    await categories.seedDefaultsIfEmpty();
  }

  Future<void> close() async {
    await db.close();
  }
}

void main() {
  late FakeSyncApi api;
  late _Device a;
  late _Device b;
  late SyncService syncA;
  late SyncService syncB;

  setUp(() async {
    api = FakeSyncApi();
    a = _Device();
    b = _Device();
    await a.init();
    await b.init();
    syncA = SyncService(db: a.db, api: api, settings: a.settings);
    syncB = SyncService(db: b.db, api: api, settings: b.settings);
  });

  tearDown(() async {
    await a.close();
    await b.close();
  });

  test('data lokal ter-push ke remote kosong', () async {
    final CategoryRow food = (await a.categories.all())
        .firstWhere((CategoryRow c) => c.name == 'Makan/Minum');
    await a.transactions.create(
      type: 'expense',
      amount: 25000,
      categoryId: food.id,
      date: DateTime(2026, 1, 10),
      note: 'seblak',
    );

    final SyncResult result = await syncA.sync(userId: 'user-1');

    expect(result.pushed, greaterThan(0));
    expect(api.tables['transactions'], isNotEmpty);
    expect(
      api.tables['transactions']!.values.single['amount'],
      25000,
    );
    expect(await a.settings.get(SettingsRepository.keySyncUserId), 'user-1');
  });

  test('data remote ter-pull ke lokal kosong', () async {
    const String categoryId = '11111111-1111-1111-1111-111111111111';
    const String transactionId = '22222222-2222-2222-2222-222222222222';
    final String now = DateTime(2026, 1, 10, 12).toUtc().toIso8601String();

    api.put('categories', <String, dynamic>{
      'id': categoryId,
      'name': 'Remote Category',
      'icon': '🧪',
      'color': '#4C6FFF',
      'type': 'expense',
      'is_default': false,
      'is_archived': false,
      'created_at': now,
      'updated_at': now,
      'deleted_at': null,
    });
    api.put('transactions', <String, dynamic>{
      'id': transactionId,
      'type': 'expense',
      'amount': 15000,
      'category_id': categoryId,
      'note': 'remote',
      'date': now,
      'created_at': now,
      'updated_at': now,
      'deleted_at': null,
    });

    await syncA.sync(userId: 'user-1');

    final List<TransactionRow> rows = await a.transactions.all();
    expect(rows.single.amount, 15000);
    expect(rows.single.categoryId, categoryId);
  });

  test('dua perangkat saling bertukar transaksi & budget', () async {
    final CategoryRow foodA = (await a.categories.all())
        .firstWhere((CategoryRow c) => c.name == 'Makan/Minum');
    await a.transactions.create(
      type: 'expense',
      amount: 25000,
      categoryId: foodA.id,
      date: DateTime(2026, 1, 10),
      note: 'seblak',
    );

    await syncA.sync(userId: 'user-1');
    await syncB.sync(userId: 'user-1');

    final List<TransactionRow> rowsB = await b.transactions.all();
    expect(rowsB.single.note, 'seblak');

    final CategoryRow foodB = (await b.categories.all())
        .firstWhere((CategoryRow c) => c.name == 'Makan/Minum');
    await b.budgets.setBudget(
      categoryId: foodB.id,
      amount: 500000,
      year: 2026,
      month: 1,
    );

    await syncB.sync(userId: 'user-1');
    await syncA.sync(userId: 'user-1');

    final List<BudgetRow> budgetsA = await a.budgets.byMonth(2026, 1);
    expect(budgetsA.single.amount, 500000);
    expect(budgetsA.single.categoryId, foodA.id);
  });

  test('remote lebih baru menang, lokal lebih baru dipertahankan', () async {
    final CategoryRow food = (await a.categories.all()).first;
    const String id = '33333333-3333-3333-3333-333333333333';
    final DateTime oldTime = DateTime(2026, 1, 1, 10);
    final DateTime newTime = DateTime(2026, 1, 2, 10);

    await a.db.into(a.db.transactions).insert(
          TransactionsCompanion.insert(
            id: id,
            type: 'expense',
            amount: 10000,
            categoryId: food.id,
            date: oldTime,
            updatedAt: Value(oldTime),
            syncStatus: const Value('local'),
          ),
        );

    api.put('transactions', <String, dynamic>{
      'id': id,
      'type': 'expense',
      'amount': 99000,
      'category_id': food.id,
      'note': '',
      'date': newTime.toUtc().toIso8601String(),
      'created_at': oldTime.toUtc().toIso8601String(),
      'updated_at': newTime.toUtc().toIso8601String(),
      'deleted_at': null,
    });

    await syncA.sync(userId: 'user-1');
    expect((await a.transactions.all()).single.amount, 99000);

    // Sekarang lokal lebih baru dari remote.
    final DateTime newer = DateTime(2026, 1, 3, 10);
    await (a.db.update(a.db.transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(
        amount: const Value(123000),
        updatedAt: Value(newer),
        syncStatus: const Value('local'),
      ),
    );
    api.put('transactions', <String, dynamic>{
      'id': id,
      'type': 'expense',
      'amount': 99000,
      'category_id': food.id,
      'note': '',
      'date': newTime.toUtc().toIso8601String(),
      'created_at': oldTime.toUtc().toIso8601String(),
      'updated_at': newTime.toUtc().toIso8601String(),
      'deleted_at': null,
    });

    await syncA.sync(userId: 'user-1');
    expect((await a.transactions.all()).single.amount, 123000);
    expect(api.tables['transactions']![id]!['amount'], 123000);
  });

  test('hapus lokal ikut ter-push sebagai tombstone', () async {
    final CategoryRow food = (await a.categories.all()).first;
    final String id = await a.transactions.create(
      type: 'expense',
      amount: 25000,
      categoryId: food.id,
      date: DateTime(2026, 1, 10),
    );
    await a.transactions.softDelete(id);

    await syncA.sync(userId: 'user-1');

    expect(
      api.tables['transactions']![id]!['deleted_at'],
      isNotNull,
    );
  });

  test('akun berbeda tidak boleh memakai data lokal yang sama', () async {
    await syncA.sync(userId: 'user-1');

    expect(
      () => syncA.sync(userId: 'user-2'),
      throwsA(isA<SyncAccountMismatch>()),
    );
  });
}
