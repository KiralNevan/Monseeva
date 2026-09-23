/// Model data murni (tanpa ketergantungan Drift / dart:ffi).
///
/// Lapisan UI memakai model ini, sehingga bisa dijalankan di platform web
/// untuk keperluan preview. Konversi dari baris database dilakukan di
/// repository/mapper.
library;

class Category {
  final String id;
  final String name;
  final String icon;
  final String color;
  final String type; // 'income' | 'expense'
  final bool isDefault;
  final bool isArchived;
  final DateTime createdAt;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.type,
    this.isDefault = false,
    this.isArchived = false,
    required this.createdAt,
  });
}

class Transaction {
  final String id;
  final String type; // 'income' | 'expense'
  final int amount;
  final String categoryId;
  final String note;
  final DateTime date;
  final DateTime createdAt;
  final String syncStatus;

  const Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.note,
    required this.date,
    required this.createdAt,
    this.syncStatus = 'local',
  });
}

/// Budget bulanan satu kategori (limit satu bulan tertentu).
class Budget {
  final String id;
  final String categoryId;
  final int amount; // limit dalam rupiah
  final int year;
  final int month;

  const Budget({
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.year,
    required this.month,
  });
}
