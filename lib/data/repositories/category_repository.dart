import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';

/// Repository kategori.
class CategoryRepository {
  final AppDatabase db;
  static const Uuid _uuid = Uuid();

  CategoryRepository(this.db);

  static const String _idNamespace = 'https://monseeva.app';

  /// ID deterministik untuk kategori bawaan supaya dua perangkat yang
  /// sinkron tidak membuat kategori default ganda.
  static String defaultCategoryId(String slug) {
    return _uuid.v5(Namespace.url.value, '$_idNamespace/category/$slug');
  }

  static const List<Map<String, String>> _defaults = [
    {
      'slug': 'makan-minum',
      'name': 'Makan/Minum',
      'icon': '🍜',
      'color': '#F2B84B',
    },
    {
      'slug': 'transport',
      'name': 'Transport',
      'icon': '🚌',
      'color': '#4C6FFF',
    },
    {
      'slug': 'kos-kontrakan',
      'name': 'Kos/Kontrakan',
      'icon': '🏠',
      'color': '#8B7CF6',
    },
    {
      'slug': 'kuota-internet',
      'name': 'Kuota/Internet',
      'icon': '📱',
      'color': '#3FB984',
    },
    {
      'slug': 'kebutuhan-kuliah',
      'name': 'Kebutuhan Kuliah',
      'icon': '📚',
      'color': '#F0679E',
    },
    {
      'slug': 'nongkrong',
      'name': 'Nongkrong',
      'icon': '☕',
      'color': '#E07A5F',
    },
    {
      'slug': 'laundry',
      'name': 'Laundry',
      'icon': '👕',
      'color': '#4CC9F0',
    },
    {
      'slug': 'kesehatan',
      'name': 'Kesehatan',
      'icon': '💊',
      'color': '#1DD1A1',
    },
    {
      'slug': 'lain-lain',
      'name': 'Lain-lain',
      'icon': '⚪',
      'color': '#9CA3AF',
    },
    {
      'slug': 'uang-saku',
      'name': 'Uang Saku',
      'icon': '💰',
      'color': '#3FB984',
      'type': 'income',
    },
  ];

  /// Isi kategori default kalau tabel masih kosong.
  ///
  /// Database lama (sebelum kategori pemasukan ada) hanya punya kategori
  /// pengeluaran. Kalau tidak ada satu pun kategori income, tambahkan
  /// "Uang Saku" supaya pemasukan bisa dicatat. Dicek termasuk kategori
  /// arsip agar kategori yang sengaja diarsipkan tidak muncul lagi.
  Future<void> seedDefaultsIfEmpty() async {
    final int count = await categoriesCount();
    if (count == 0) {
      await _insertDefaults(_defaults);
      return;
    }

    final int incomeCount = await _countByType('income');
    if (incomeCount > 0) return;

    final Map<String, String> incomeDefault = _defaults.firstWhere(
      (Map<String, String> cat) => cat['type'] == 'income',
    );
    await _insertDefault(incomeDefault);
  }

  /// Pindahkan kategori default lama (UUID acak) ke ID deterministik.
  ///
  /// Referensi transaksi & budget ikut dipindahkan, lalu baris lama
  /// di-soft-delete. Dipanggil saat bootstrap dan sebelum sync pertama.
  Future<void> normalizeDefaultCategoryIds() async {
    for (final Map<String, String> def in _defaults) {
      final String stableId = defaultCategoryId(def['slug']!);
      final List<CategoryRow> rows = await (db.select(db.categories)
            ..where(
              (c) =>
                  c.name.equals(def['name']!) &
                  c.isDefault.equals(true) &
                  c.id.equals(stableId).not(),
            ))
          .get();
      for (final CategoryRow row in rows) {
        await _remapCategory(row, stableId);
      }
    }
  }

  Future<void> _remapCategory(CategoryRow old, String stableId) async {
    await db.transaction(() async {
      final DateTime now = DateTime.now();
      final CategoryRow? stable = await (db.select(db.categories)
            ..where((c) => c.id.equals(stableId)))
          .getSingleOrNull();

      await (db.update(db.transactions)
            ..where((t) => t.categoryId.equals(old.id)))
          .write(
        TransactionsCompanion(
          categoryId: Value(stableId),
          updatedAt: Value(now),
          syncStatus: const Value('local'),
        ),
      );

      final List<BudgetRow> oldBudgets = await (db.select(db.budgets)
            ..where((b) => b.categoryId.equals(old.id)))
          .get();
      for (final BudgetRow budget in oldBudgets) {
        final BudgetRow? conflict = await (db.select(db.budgets)
              ..where(
                (b) =>
                    b.categoryId.equals(stableId) &
                    b.year.equals(budget.year) &
                    b.month.equals(budget.month),
              ))
            .getSingleOrNull();
        if (conflict != null) {
          if (conflict.deletedAt != null && budget.deletedAt == null) {
            await (db.update(db.budgets)
                  ..where((b) => b.id.equals(conflict.id)))
                .write(
              BudgetsCompanion(
                amount: Value(budget.amount),
                deletedAt: const Value(null),
                updatedAt: Value(now),
                syncStatus: const Value('local'),
              ),
            );
          }
          await (db.delete(db.budgets)..where((b) => b.id.equals(budget.id)))
              .go();
        } else {
          await (db.update(db.budgets)..where((b) => b.id.equals(budget.id)))
              .write(
            BudgetsCompanion(
              categoryId: Value(stableId),
              updatedAt: Value(now),
              syncStatus: const Value('local'),
            ),
          );
        }
      }

      if (stable == null) {
        await (db.update(db.categories)..where((c) => c.id.equals(old.id)))
            .write(
          CategoriesCompanion(
            id: Value(stableId),
            updatedAt: Value(now),
            syncStatus: const Value('local'),
          ),
        );
      } else {
        await (db.update(db.categories)..where((c) => c.id.equals(old.id)))
            .write(
          CategoriesCompanion(
            isArchived: const Value(true),
            deletedAt: Value(now),
            updatedAt: Value(now),
            syncStatus: const Value('pendingDelete'),
          ),
        );
      }
    });
  }

  Future<void> _insertDefaults(List<Map<String, String>> defaults) {
    return db.batch((Batch batch) {
      for (final Map<String, String> cat in defaults) {
        batch.insert(db.categories, _companionFor(cat));
      }
    });
  }

  Future<void> _insertDefault(Map<String, String> cat) {
    return db.into(db.categories).insert(_companionFor(cat));
  }

  CategoriesCompanion _companionFor(Map<String, String> cat) {
    return CategoriesCompanion.insert(
      id: defaultCategoryId(cat['slug']!),
      name: cat['name']!,
      icon: cat['icon']!,
      color: cat['color']!,
      type: Value(cat['type'] ?? 'expense'),
      isDefault: const Value(true),
      updatedAt: Value(DateTime.now()),
      syncStatus: const Value('local'),
    );
  }

  Future<int> _countByType(String type) async {
    final Expression<int> expr = db.categories.id.count();
    final query = db.selectOnly(db.categories)
      ..addColumns([expr])
      ..where(
        db.categories.type.equals(type) & db.categories.deletedAt.isNull(),
      );
    final row = await query.getSingle();
    return row.read(expr) ?? 0;
  }

  Future<int> categoriesCount() async {
    final Expression<int> expr = db.categories.id.count();
    final query = db.selectOnly(db.categories)
      ..addColumns([expr])
      ..where(db.categories.deletedAt.isNull());
    final row = await query.getSingle();
    return row.read(expr) ?? 0;
  }

  Future<List<CategoryRow>> all({
    String? type,
    bool includeArchived = false,
  }) {
    final SimpleSelectStatement<$CategoriesTable, CategoryRow> q =
        db.select(db.categories)..where((c) => c.deletedAt.isNull());
    if (!includeArchived) {
      q.where((c) => c.isArchived.equals(false));
    }
    if (type != null) {
      q.where((c) => c.type.equals(type));
    }
    q.orderBy([(c) => OrderingTerm.asc(c.name)]);
    return q.get();
  }

  Stream<List<CategoryRow>> watchAll({
    String? type,
    bool includeArchived = false,
  }) {
    final SimpleSelectStatement<$CategoriesTable, CategoryRow> q =
        db.select(db.categories)..where((c) => c.deletedAt.isNull());
    if (!includeArchived) {
      q.where((c) => c.isArchived.equals(false));
    }
    if (type != null) {
      q.where((c) => c.type.equals(type));
    }
    q.orderBy([(c) => OrderingTerm.asc(c.name)]);
    return q.watch();
  }

  Future<String> create({
    required String name,
    required String icon,
    required String color,
    String type = 'expense',
  }) async {
    final String id = _uuid.v4();
    await db.into(db.categories).insert(
          CategoriesCompanion.insert(
            id: id,
            name: name,
            icon: icon,
            color: color,
            type: Value(type),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('local'),
          ),
        );
    return id;
  }

  Future<void> archive(String id) {
    return (db.update(db.categories)..where((c) => c.id.equals(id))).write(
      CategoriesCompanion(
        isArchived: const Value(true),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('local'),
      ),
    );
  }

  /// Semua baris kategori (termasuk tombstone) untuk sync.
  Future<List<CategoryRow>> allForSync() {
    return db.select(db.categories).get();
  }

  Future<void> upsertFromSync(CategoriesCompanion row) {
    return db.into(db.categories).insertOnConflictUpdate(row);
  }
}
