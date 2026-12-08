import 'package:drift/drift.dart' show Value;

import '../../data/database/app_database.dart';
import '../../data/repositories/budget_repository.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/goal_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/sync_repository.dart';
import '../../data/repositories/transaction_repository.dart';
import 'sync_api.dart';

export 'sync_api.dart';

/// Hasil satu putaran sinkronisasi.
class SyncResult {
  final int pulled;
  final int pushed;
  final DateTime finishedAt;

  const SyncResult({
    required this.pulled,
    required this.pushed,
    required this.finishedAt,
  });
}

/// Dilempar kalau perangkat sudah terhubung ke akun sync lain.
class SyncAccountMismatch implements Exception {
  const SyncAccountMismatch();

  @override
  String toString() =>
      'Perangkat ini sudah terhubung ke akun lain. Hapus data lokal untuk '
      'memakai akun baru.';
}

/// Sinkronisasi dua arah sederhana (full sync, last-write-wins).
class SyncService {
  SyncService({
    required this.db,
    required this.api,
    required this.settings,
  })  : categories = CategoryRepository(db),
        transactions = TransactionRepository(db),
        budgets = BudgetRepository(db),
        goals = GoalRepository(db),
        syncRepository = SyncRepository(db);

  final AppDatabase db;
  final SyncApi api;
  final SettingsRepository settings;
  final CategoryRepository categories;
  final TransactionRepository transactions;
  final BudgetRepository budgets;
  final GoalRepository goals;
  final SyncRepository syncRepository;

  Future<SyncResult> sync({required String userId}) async {
    final String? storedUserId =
        await settings.get(SettingsRepository.keySyncUserId);
    if (storedUserId != null && storedUserId != userId) {
      throw const SyncAccountMismatch();
    }

    // Pastikan data bawaan memakai ID stabil sebelum bertemu data remote.
    await categories.normalizeDefaultCategoryIds();
    await budgets.normalizeBudgetIds();

    int pulled = 0;
    pulled += await _mergeCategories(await api.fetchCategories());
    pulled += await _mergeTransactions(await api.fetchTransactions());
    pulled += await _mergeBudgets(await api.fetchBudgets());
    pulled += await _mergeGoals(await api.fetchGoals());

    final List<CategoryRow> localCategories = await categories.allForSync();
    final List<TransactionRow> localTransactions =
        await transactions.allForSync();
    final List<BudgetRow> localBudgets = await budgets.allForSync();
    final List<GoalRow> localGoals = await goals.allForSync();

    await api.upsertCategories(
      localCategories.map(_categoryToRemote).toList(),
    );
    await api.upsertTransactions(
      localTransactions.map(_transactionToRemote).toList(),
    );
    await api.upsertBudgets(localBudgets.map(_budgetToRemote).toList());
    await api.upsertGoals(localGoals.map(_goalToRemote).toList());

    await syncRepository.markAllSynced();

    final DateTime finishedAt = DateTime.now();
    await settings.set(SettingsRepository.keySyncUserId, userId);
    await settings.set(
      SettingsRepository.keyLastSyncAt,
      finishedAt.toUtc().toIso8601String(),
    );

    return SyncResult(
      pulled: pulled,
      pushed: localCategories.length +
          localTransactions.length +
          localBudgets.length +
          localGoals.length,
      finishedAt: finishedAt,
    );
  }

  Future<int> _mergeCategories(List<Map<String, dynamic>> remote) async {
    final Map<String, CategoryRow> local = <String, CategoryRow>{
      for (final CategoryRow row in await categories.allForSync()) row.id: row,
    };
    int applied = 0;
    for (final Map<String, dynamic> map in remote) {
      final String id = _string(map, 'id');
      final CategoryRow? localRow = local[id];
      final DateTime remoteUpdated =
          _date(map['updated_at'] ?? map['created_at']);
      if (_shouldApply(
        localExists: localRow != null,
        localUpdated:
            localRow == null ? null : localRow.updatedAt ?? localRow.createdAt,
        remoteUpdated: remoteUpdated,
        localDeleted: localRow?.deletedAt != null,
        remoteDeleted: map['deleted_at'] != null,
      )) {
        await categories.upsertFromSync(_categoryFromRemote(map));
        applied++;
      }
    }
    return applied;
  }

  Future<int> _mergeTransactions(List<Map<String, dynamic>> remote) async {
    final Map<String, TransactionRow> local = <String, TransactionRow>{
      for (final TransactionRow row in await transactions.allForSync())
        row.id: row,
    };
    int applied = 0;
    for (final Map<String, dynamic> map in remote) {
      final String id = _string(map, 'id');
      final TransactionRow? localRow = local[id];
      final DateTime remoteUpdated =
          _date(map['updated_at'] ?? map['created_at']);
      if (_shouldApply(
        localExists: localRow != null,
        localUpdated:
            localRow == null ? null : localRow.updatedAt ?? localRow.createdAt,
        remoteUpdated: remoteUpdated,
        localDeleted: localRow?.deletedAt != null,
        remoteDeleted: map['deleted_at'] != null,
      )) {
        await transactions.upsertFromSync(_transactionFromRemote(map));
        applied++;
      }
    }
    return applied;
  }

  Future<int> _mergeBudgets(List<Map<String, dynamic>> remote) async {
    final Map<String, BudgetRow> local = <String, BudgetRow>{
      for (final BudgetRow row in await budgets.allForSync()) row.id: row,
    };
    int applied = 0;
    for (final Map<String, dynamic> map in remote) {
      final String id = _string(map, 'id');
      final BudgetRow? localRow = local[id];
      final DateTime remoteUpdated =
          _date(map['updated_at'] ?? map['created_at']);
      if (_shouldApply(
        localExists: localRow != null,
        localUpdated:
            localRow == null ? null : localRow.updatedAt ?? localRow.createdAt,
        remoteUpdated: remoteUpdated,
        localDeleted: localRow?.deletedAt != null,
        remoteDeleted: map['deleted_at'] != null,
      )) {
        await budgets.upsertFromSync(_budgetFromRemote(map));
        applied++;
      }
    }
    return applied;
  }

  Future<int> _mergeGoals(List<Map<String, dynamic>> remote) async {
    final Map<String, GoalRow> local = <String, GoalRow>{
      for (final GoalRow row in await goals.allForSync()) row.id: row,
    };
    int applied = 0;
    for (final Map<String, dynamic> map in remote) {
      final String id = _string(map, 'id');
      final GoalRow? localRow = local[id];
      final DateTime remoteUpdated =
          _date(map['updated_at'] ?? map['created_at']);
      if (_shouldApply(
        localExists: localRow != null,
        localUpdated:
            localRow == null ? null : localRow.updatedAt ?? localRow.createdAt,
        remoteUpdated: remoteUpdated,
        localDeleted: localRow?.deletedAt != null,
        remoteDeleted: map['deleted_at'] != null,
      )) {
        await goals.upsertFromSync(_goalFromRemote(map));
        applied++;
      }
    }
    return applied;
  }

  /// LWW: remote menang hanya kalau lebih baru. Kalau timestamp sama,
  /// tombstone menang; selain itu pertahankan lokal agar perubahan yang belum
  /// ter-push tidak hilang.
  bool _shouldApply({
    required bool localExists,
    required DateTime? localUpdated,
    required DateTime remoteUpdated,
    required bool localDeleted,
    required bool remoteDeleted,
  }) {
    if (!localExists) return true;
    if (remoteUpdated.isAfter(localUpdated!)) return true;
    if (remoteUpdated.isBefore(localUpdated)) return false;
    return remoteDeleted && !localDeleted;
  }

  Map<String, dynamic> _categoryToRemote(CategoryRow row) {
    return <String, dynamic>{
      'id': row.id,
      'name': row.name,
      'icon': row.icon,
      'color': row.color,
      'type': row.type,
      'is_default': row.isDefault,
      'is_archived': row.isArchived,
      'created_at': _iso(row.createdAt),
      'updated_at': _iso(row.updatedAt ?? row.createdAt),
      'deleted_at': _isoOrNull(row.deletedAt),
    };
  }

  Map<String, dynamic> _transactionToRemote(TransactionRow row) {
    return <String, dynamic>{
      'id': row.id,
      'type': row.type,
      'amount': row.amount,
      'category_id': row.categoryId,
      'note': row.note,
      'date': _iso(row.date),
      'created_at': _iso(row.createdAt),
      'updated_at': _iso(row.updatedAt ?? row.createdAt),
      'deleted_at': _isoOrNull(row.deletedAt),
    };
  }

  Map<String, dynamic> _budgetToRemote(BudgetRow row) {
    return <String, dynamic>{
      'id': row.id,
      'category_id': row.categoryId,
      'amount': row.amount,
      'year': row.year,
      'month': row.month,
      'created_at': _iso(row.createdAt),
      'updated_at': _iso(row.updatedAt ?? row.createdAt),
      'deleted_at': _isoOrNull(row.deletedAt),
    };
  }

  Map<String, dynamic> _goalToRemote(GoalRow row) {
    return <String, dynamic>{
      'id': row.id,
      'name': row.name,
      'target_amount': row.targetAmount,
      'saved_amount': row.savedAmount,
      'deadline': _isoOrNull(row.deadline),
      'icon': row.icon,
      'color': row.color,
      'created_at': _iso(row.createdAt),
      'updated_at': _iso(row.updatedAt ?? row.createdAt),
      'deleted_at': _isoOrNull(row.deletedAt),
    };
  }

  CategoriesCompanion _categoryFromRemote(Map<String, dynamic> map) {
    final DateTime createdAt = _date(map['created_at']);
    return CategoriesCompanion.insert(
      id: _string(map, 'id'),
      name: _string(map, 'name'),
      icon: _string(map, 'icon'),
      color: _string(map, 'color'),
      type: Value(_stringOr(map, 'type', 'expense')),
      isDefault: Value(_boolOr(map, 'is_default', false)),
      isArchived: Value(_boolOr(map, 'is_archived', false)),
      createdAt: Value(createdAt),
      updatedAt: Value(_date(map['updated_at'] ?? map['created_at'])),
      deletedAt: Value(_nullableDate(map['deleted_at'])),
      syncStatus: const Value('synced'),
    );
  }

  TransactionsCompanion _transactionFromRemote(Map<String, dynamic> map) {
    final DateTime createdAt = _date(map['created_at']);
    return TransactionsCompanion.insert(
      id: _string(map, 'id'),
      type: _string(map, 'type'),
      amount: _int(map, 'amount'),
      categoryId: _string(map, 'category_id'),
      note: Value(_stringOr(map, 'note', '')),
      date: _date(map['date']),
      createdAt: Value(createdAt),
      updatedAt: Value(_date(map['updated_at'] ?? map['created_at'])),
      deletedAt: Value(_nullableDate(map['deleted_at'])),
      syncStatus: const Value('synced'),
    );
  }

  BudgetsCompanion _budgetFromRemote(Map<String, dynamic> map) {
    final DateTime createdAt = _date(map['created_at']);
    return BudgetsCompanion.insert(
      id: _string(map, 'id'),
      categoryId: _string(map, 'category_id'),
      amount: _int(map, 'amount'),
      year: _int(map, 'year'),
      month: _int(map, 'month'),
      createdAt: Value(createdAt),
      updatedAt: Value(_date(map['updated_at'] ?? map['created_at'])),
      deletedAt: Value(_nullableDate(map['deleted_at'])),
      syncStatus: const Value('synced'),
    );
  }

  GoalsCompanion _goalFromRemote(Map<String, dynamic> map) {
    final DateTime createdAt = _date(map['created_at']);
    return GoalsCompanion.insert(
      id: _string(map, 'id'),
      name: _string(map, 'name'),
      targetAmount: _int(map, 'target_amount'),
      savedAmount: Value(_intOr(map, 'saved_amount', 0)),
      deadline: Value(_nullableDate(map['deadline'])),
      icon: Value(_stringOr(map, 'icon', '🎯')),
      color: Value(_stringOr(map, 'color', '#4C6FFF')),
      createdAt: Value(createdAt),
      updatedAt: Value(_date(map['updated_at'] ?? map['created_at'])),
      deletedAt: Value(_nullableDate(map['deleted_at'])),
      syncStatus: const Value('synced'),
    );
  }

  String _iso(DateTime value) => value.toUtc().toIso8601String();

  String? _isoOrNull(DateTime? value) => value?.toUtc().toIso8601String();

  DateTime _date(Object? value) {
    if (value is String) {
      final DateTime? parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed.toLocal();
    }
    throw FormatException('Tanggal sync tidak valid: $value');
  }

  DateTime? _nullableDate(Object? value) {
    if (value == null) return null;
    return _date(value);
  }

  String _string(Map<String, dynamic> map, String key) {
    final Object? value = map[key];
    if (value is String) return value;
    throw FormatException('Field "$key" harus teks');
  }

  String _stringOr(Map<String, dynamic> map, String key, String fallback) {
    final Object? value = map[key];
    if (value == null) return fallback;
    if (value is String) return value;
    throw FormatException('Field "$key" harus teks');
  }

  int _int(Map<String, dynamic> map, String key) {
    final Object? value = map[key];
    if (value is int) return value;
    if (value is num) return value.toInt();
    throw FormatException('Field "$key" harus angka');
  }

  int _intOr(Map<String, dynamic> map, String key, int fallback) {
    final Object? value = map[key];
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is num) return value.toInt();
    throw FormatException('Field "$key" harus angka');
  }

  bool _boolOr(Map<String, dynamic> map, String key, bool fallback) {
    final Object? value = map[key];
    if (value == null) return fallback;
    if (value is bool) return value;
    throw FormatException('Field "$key" harus boolean');
  }
}
