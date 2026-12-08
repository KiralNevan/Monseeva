import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';

/// Repository kategori.
class CategoryRepository {
  final AppDatabase db;
  static const Uuid _uuid = Uuid();

  CategoryRepository(this.db);

  static const List<Map<String, String>> _defaults = [
    {'name': 'Makan/Minum', 'icon': '🍜', 'color': '#F2B84B'},
    {'name': 'Transport', 'icon': '🚌', 'color': '#4C6FFF'},
    {'name': 'Kos/Kontrakan', 'icon': '🏠', 'color': '#8B7CF6'},
    {'name': 'Kuota/Internet', 'icon': '📱', 'color': '#3FB984'},
    {'name': 'Kebutuhan Kuliah', 'icon': '📚', 'color': '#F0679E'},
    {'name': 'Nongkrong', 'icon': '☕', 'color': '#E07A5F'},
    {'name': 'Laundry', 'icon': '👕', 'color': '#4CC9F0'},
    {'name': 'Kesehatan', 'icon': '💊', 'color': '#1DD1A1'},
    {'name': 'Lain-lain', 'icon': '⚪', 'color': '#9CA3AF'},
    {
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
      id: _uuid.v4(),
      name: cat['name']!,
      icon: cat['icon']!,
      color: cat['color']!,
      type: Value(cat['type'] ?? 'expense'),
      isDefault: const Value(true),
    );
  }

  Future<int> _countByType(String type) async {
    final Expression<int> expr = db.categories.id.count();
    final query = db.selectOnly(db.categories)
      ..addColumns([expr])
      ..where(db.categories.type.equals(type));
    final row = await query.getSingle();
    return row.read(expr) ?? 0;
  }

  Future<int> categoriesCount() async {
    final Expression<int> expr = db.categories.id.count();
    final query = db.selectOnly(db.categories)..addColumns([expr]);
    final row = await query.getSingle();
    return row.read(expr) ?? 0;
  }

  Future<List<CategoryRow>> all({
    String? type,
    bool includeArchived = false,
  }) {
    final SimpleSelectStatement<$CategoriesTable, CategoryRow> q =
        db.select(db.categories);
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
        db.select(db.categories);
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
          ),
        );
    return id;
  }

  Future<void> archive(String id) {
    return (db.update(db.categories)..where((c) => c.id.equals(id)))
        .write(const CategoriesCompanion(isArchived: Value(true)));
  }
}
