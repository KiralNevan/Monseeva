import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'settings_repository.dart';

/// Ekspor/impor seluruh data Monseeva sebagai JSON.
///
/// Semua akses tabel dilakukan di sini supaya UI tidak perlu menyentuh Drift
/// langsung. Format sengaja memakai map biasa agar mudah diuji dan bisa
/// dipindahkan antarversi aplikasi.
class BackupRepository {
  final AppDatabase db;

  BackupRepository(this.db);

  static const String format = 'monseeva-backup';
  static const int formatVersion = 1;

  /// Ambil seluruh data (termasuk kategori/transaksi yang diarsipkan atau
  /// soft-delete) agar restore benar-benar mengembalikan kondisi terakhir.
  Future<Map<String, dynamic>> exportData() async {
    final List<CategoryRow> categories = await db.select(db.categories).get();
    final List<TransactionRow> transactions =
        await db.select(db.transactions).get();
    final List<BudgetRow> budgets = await db.select(db.budgets).get();
    final List<GoalRow> goals = await db.select(db.goals).get();
    final List<SettingRow> settingRows = await db.select(db.appSettings).get();

    return <String, dynamic>{
      'format': format,
      'version': formatVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'categories': categories.map(_categoryToJson).toList(),
      'transactions': transactions.map(_transactionToJson).toList(),
      'budgets': budgets.map(_budgetToJson).toList(),
      'goals': goals.map(_goalToJson).toList(),
      'settings': <String, String>{
        for (final SettingRow row in settingRows) row.key: row.value,
      },
    };
  }

  /// Ganti seluruh data dengan isi backup.
  ///
  /// Validasi dilakukan sebelum data lama dihapus, jadi file rusak tidak
  /// menghapus catatan user.
  Future<void> importData(Map<String, dynamic> data) async {
    if (data['format'] != format) {
      throw const FormatException('File bukan backup Monseeva');
    }
    final Object? version = data['version'];
    if (version is! int || version < 1 || version > formatVersion) {
      throw const FormatException('Versi backup tidak didukung');
    }

    final List<CategoriesCompanion> categoryRows = _listOfMaps(
      data['categories'],
      'categories',
    ).map(_categoryFromJson).toList();
    final List<TransactionsCompanion> transactionRows = _listOfMaps(
      data['transactions'],
      'transactions',
    ).map(_transactionFromJson).toList();
    final List<BudgetsCompanion> budgetRows = _listOfMaps(
      data['budgets'],
      'budgets',
    ).map(_budgetFromJson).toList();
    final List<GoalsCompanion> goalRows = _listOfMaps(
      data['goals'],
      'goals',
    ).map(_goalFromJson).toList();
    final Map<String, String> settingValues = _settingsFromJson(
      data['settings'],
    );

    await db.transaction(() async {
      await db.delete(db.transactions).go();
      await db.delete(db.budgets).go();
      await db.delete(db.goals).go();
      await db.delete(db.categories).go();
      await db.delete(db.appSettings).go();

      await db.batch((Batch batch) {
        for (final CategoriesCompanion row in categoryRows) {
          batch.insert(db.categories, row);
        }
        for (final TransactionsCompanion row in transactionRows) {
          batch.insert(db.transactions, row);
        }
        for (final BudgetsCompanion row in budgetRows) {
          batch.insert(db.budgets, row);
        }
        for (final GoalsCompanion row in goalRows) {
          batch.insert(db.goals, row);
        }
        for (final MapEntry<String, String> entry in settingValues.entries) {
          batch.insert(
            db.appSettings,
            AppSettingsCompanion.insert(
              key: entry.key,
              value: entry.value,
              updatedAt: Value(DateTime.now()),
            ),
          );
        }
      });

      // Jangan sampai restore membuat user mengulang onboarding.
      await db.into(db.appSettings).insertOnConflictUpdate(
            AppSettingsCompanion.insert(
              key: SettingsRepository.keyOnboarded,
              value: 'true',
              updatedAt: Value(DateTime.now()),
            ),
          );
    });
  }

  Map<String, dynamic> _categoryToJson(CategoryRow row) {
    return <String, dynamic>{
      'id': row.id,
      'name': row.name,
      'icon': row.icon,
      'color': row.color,
      'type': row.type,
      'isDefault': row.isDefault,
      'isArchived': row.isArchived,
      'createdAt': row.createdAt.toIso8601String(),
      'updatedAt': row.updatedAt?.toIso8601String(),
      'deletedAt': row.deletedAt?.toIso8601String(),
      'syncStatus': row.syncStatus,
    };
  }

  Map<String, dynamic> _transactionToJson(TransactionRow row) {
    return <String, dynamic>{
      'id': row.id,
      'type': row.type,
      'amount': row.amount,
      'categoryId': row.categoryId,
      'note': row.note,
      'date': row.date.toIso8601String(),
      'createdAt': row.createdAt.toIso8601String(),
      'updatedAt': row.updatedAt?.toIso8601String(),
      'deletedAt': row.deletedAt?.toIso8601String(),
      'syncStatus': row.syncStatus,
    };
  }

  Map<String, dynamic> _budgetToJson(BudgetRow row) {
    return <String, dynamic>{
      'id': row.id,
      'categoryId': row.categoryId,
      'amount': row.amount,
      'year': row.year,
      'month': row.month,
      'createdAt': row.createdAt.toIso8601String(),
      'updatedAt': row.updatedAt?.toIso8601String(),
      'deletedAt': row.deletedAt?.toIso8601String(),
      'syncStatus': row.syncStatus,
    };
  }

  Map<String, dynamic> _goalToJson(GoalRow row) {
    return <String, dynamic>{
      'id': row.id,
      'name': row.name,
      'targetAmount': row.targetAmount,
      'savedAmount': row.savedAmount,
      'deadline': row.deadline?.toIso8601String(),
      'icon': row.icon,
      'color': row.color,
      'createdAt': row.createdAt.toIso8601String(),
      'updatedAt': row.updatedAt?.toIso8601String(),
      'deletedAt': row.deletedAt?.toIso8601String(),
      'syncStatus': row.syncStatus,
    };
  }

  CategoriesCompanion _categoryFromJson(Map<String, dynamic> json) {
    final DateTime createdAt = _date(json, 'createdAt');
    return CategoriesCompanion.insert(
      id: _string(json, 'id'),
      name: _string(json, 'name'),
      icon: _string(json, 'icon'),
      color: _string(json, 'color'),
      type: Value(_string(json, 'type')),
      isDefault: Value(_bool(json, 'isDefault')),
      isArchived: Value(_bool(json, 'isArchived')),
      createdAt: Value(createdAt),
      updatedAt: Value(_nullableDate(json, 'updatedAt') ?? createdAt),
      deletedAt: Value(_nullableDate(json, 'deletedAt')),
      syncStatus: Value(_stringOr(json, 'syncStatus', 'local')),
    );
  }

  TransactionsCompanion _transactionFromJson(Map<String, dynamic> json) {
    return TransactionsCompanion.insert(
      id: _string(json, 'id'),
      type: _string(json, 'type'),
      amount: _int(json, 'amount'),
      categoryId: _string(json, 'categoryId'),
      note: Value(_string(json, 'note')),
      date: _date(json, 'date'),
      createdAt: Value(_date(json, 'createdAt')),
      updatedAt: Value(_nullableDate(json, 'updatedAt')),
      deletedAt: Value(_nullableDate(json, 'deletedAt')),
      syncStatus: Value(_string(json, 'syncStatus')),
    );
  }

  BudgetsCompanion _budgetFromJson(Map<String, dynamic> json) {
    return BudgetsCompanion.insert(
      id: _string(json, 'id'),
      categoryId: _string(json, 'categoryId'),
      amount: _int(json, 'amount'),
      year: _int(json, 'year'),
      month: _int(json, 'month'),
      createdAt: Value(_date(json, 'createdAt')),
      updatedAt: Value(_nullableDate(json, 'updatedAt')),
      deletedAt: Value(_nullableDate(json, 'deletedAt')),
      syncStatus: Value(_stringOr(json, 'syncStatus', 'local')),
    );
  }

  GoalsCompanion _goalFromJson(Map<String, dynamic> json) {
    return GoalsCompanion.insert(
      id: _string(json, 'id'),
      name: _string(json, 'name'),
      targetAmount: _int(json, 'targetAmount'),
      savedAmount: Value(_int(json, 'savedAmount')),
      deadline: Value(_nullableDate(json, 'deadline')),
      icon: Value(_string(json, 'icon')),
      color: Value(_string(json, 'color')),
      createdAt: Value(_date(json, 'createdAt')),
      updatedAt: Value(_nullableDate(json, 'updatedAt')),
      deletedAt: Value(_nullableDate(json, 'deletedAt')),
      syncStatus: Value(_string(json, 'syncStatus')),
    );
  }

  Map<String, String> _settingsFromJson(Object? raw) {
    if (raw == null) return const <String, String>{};
    if (raw is! Map) {
      throw const FormatException('Field "settings" harus berupa objek');
    }
    final Map<String, String> result = <String, String>{};
    raw.forEach((Object? key, Object? value) {
      if (key is! String || value is! String) {
        throw const FormatException('Isi settings harus teks');
      }
      result[key] = value;
    });
    return result;
  }

  List<Map<String, dynamic>> _listOfMaps(Object? raw, String field) {
    if (raw is! List) {
      throw FormatException('Field "$field" harus berupa daftar');
    }
    return raw.map((Object? item) {
      if (item is! Map) {
        throw FormatException('Isi "$field" harus berupa objek');
      }
      return Map<String, dynamic>.from(item);
    }).toList();
  }

  String _string(Map<String, dynamic> json, String key) {
    final Object? value = json[key];
    if (value is String) return value;
    throw FormatException('Field "$key" harus berupa teks');
  }

  String _stringOr(Map<String, dynamic> json, String key, String fallback) {
    final Object? value = json[key];
    if (value == null) return fallback;
    if (value is String) return value;
    throw FormatException('Field "$key" harus berupa teks');
  }

  int _int(Map<String, dynamic> json, String key) {
    final Object? value = json[key];
    if (value is int) return value;
    throw FormatException('Field "$key" harus berupa angka bulat');
  }

  bool _bool(Map<String, dynamic> json, String key) {
    final Object? value = json[key];
    if (value is bool) return value;
    throw FormatException('Field "$key" harus berupa boolean');
  }

  DateTime _date(Map<String, dynamic> json, String key) {
    final DateTime? value = _nullableDate(json, key);
    if (value == null) {
      throw FormatException('Field "$key" tidak boleh kosong');
    }
    return value;
  }

  DateTime? _nullableDate(Map<String, dynamic> json, String key) {
    final Object? value = json[key];
    if (value == null) return null;
    if (value is String) {
      final DateTime? parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed;
    }
    throw FormatException('Field "$key" bukan tanggal yang valid');
  }
}
