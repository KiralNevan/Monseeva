// Entry point KHUSUS PREVIEW WEB (localhost).
//
// Drift/SQLite memakai `dart:ffi` yang tidak didukung di web, jadi file ini
// mengganti provider data dengan data dummy in-memory supaya UI bisa dilihat
// di browser. Data TIDAK tersimpan (read-only).
//
// Jalankan: flutter run -d chrome -t lib/main_web.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/backend/auth_service.dart';
import 'core/providers.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_provider.dart';
import 'data/models.dart';
import 'features/startup/startup_gate.dart';

// ---- Data dummy ----

final List<Category> _dummyCategories = [
  _cat('c1', 'Makan/Minum', '🍜', '#F2B84B'),
  _cat('c2', 'Transport', '🚌', '#4C6FFF'),
  _cat('c3', 'Kos/Kontrakan', '🏠', '#8B7CF6'),
  _cat('c4', 'Kuota/Internet', '📱', '#3FB984'),
  _cat('c5', 'Kebutuhan Kuliah', '📚', '#F0679E'),
  _cat('c6', 'Nongkrong', '☕', '#E07A5F'),
  _cat('c7', 'Laundry', '👕', '#4CC9F0'),
  _cat('c8', 'Kesehatan', '💊', '#1DD1A1'),
  _cat('c9', 'Lain-lain', '⚪', '#9CA3AF'),
  _cat('c10', 'Uang Saku', '💰', '#3FB984', type: 'income'),
];

Category _cat(
  String id,
  String name,
  String icon,
  String color, {
  String type = 'expense',
}) =>
    Category(
      id: id,
      name: name,
      icon: icon,
      color: color,
      type: type,
      isDefault: true,
      createdAt: DateTime(2025, 1, 1),
    );

List<Transaction> _dummyTransactions() {
  final DateTime now = DateTime.now();
  Transaction tx(
    String id,
    String type,
    int amount,
    String catId,
    String note,
    int daysAgo,
    int hour,
  ) =>
      Transaction(
        id: id,
        type: type,
        amount: amount,
        categoryId: catId,
        note: note,
        date: DateTime(now.year, now.month, now.day - daysAgo, hour, 30),
        createdAt: now,
      );

  return [
    tx('t1', 'income', 2500000, 'c10', 'Uang saku bulan ini', 12, 7),
    tx('t2', 'expense', 25000, 'c1', 'seblak', 0, 12),
    tx('t3', 'expense', 12000, 'c2', 'angkot kampus', 0, 8),
    tx('t4', 'expense', 28000, 'c6', 'kopi bareng', 1, 19),
    tx('t5', 'expense', 20000, 'c7', 'laundry mingguan', 1, 9),
    tx('t6', 'expense', 50000, 'c4', 'kuota 15GB', 2, 20),
    tx('t7', 'expense', 85000, 'c1', 'makan mingguan', 3, 13),
    tx('t8', 'expense', 150000, 'c5', 'print tugas akhir', 4, 10),
    tx('t9', 'expense', 500000, 'c3', 'bayar kos', 5, 8),
    tx('t10', 'expense', 35000, 'c1', 'nasi padang', 6, 12),
    tx('t11', 'expense', 45000, 'c6', 'nongkrong cafe', 7, 21),
    tx('t12', 'expense', 18000, 'c2', 'ojek online', 8, 17),
  ];
}

/// Budget dummy untuk preview web (bulan berjalan).
List<Budget> _dummyBudgets() {
  final DateTime now = DateTime.now();
  Budget b(String id, String categoryId, int amount) => Budget(
        id: id,
        categoryId: categoryId,
        amount: amount,
        year: now.year,
        month: now.month,
      );

  return [
    b('b1', 'c1', 600000), // Makan/Minum
    b('b2', 'c2', 200000), // Transport
    b('b3', 'c4', 100000), // Kuota/Internet
    b('b4', 'c6', 300000), // Nongkrong
  ];
}

/// Goal dummy untuk preview web.
List<Goal> _dummyGoals() {
  final DateTime now = DateTime.now();
  return [
    Goal(
      id: 'g1',
      name: 'Beli Laptop',
      targetAmount: 8000000,
      savedAmount: 3200000,
      deadline: DateTime(now.year, now.month + 4, 1),
      icon: '💻',
      color: '#4C6FFF',
      createdAt: now,
    ),
    Goal(
      id: 'g2',
      name: 'Dana Liburan',
      targetAmount: 2000000,
      savedAmount: 500000,
      deadline: DateTime(now.year + 1, 1, 1),
      icon: '✈️',
      color: '#3FB984',
      createdAt: now,
    ),
    Goal(
      id: 'g3',
      name: 'Celengan Darurat',
      targetAmount: 1000000,
      savedAmount: 1000000,
      icon: '💰',
      color: '#F0679E',
      createdAt: now,
    ),
  ];
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  runApp(
    ProviderScope(
      overrides: [
        categoriesProvider
            .overrideWith((ref) => Stream.value(_dummyCategories)),
        allCategoriesProvider
            .overrideWith((ref) => Stream.value(_dummyCategories)),
        allTransactionsProvider
            .overrideWith((ref) => Stream.value(_dummyTransactions())),
        allBudgetsProvider.overrideWith((ref) => Stream.value(_dummyBudgets())),
        allGoalsProvider.overrideWith((ref) => Stream.value(_dummyGoals())),
        themeModeProvider.overrideWith((ref) => ThemeMode.light),
        bootstrapProvider.overrideWithValue(() async {}),
        onboardedProvider.overrideWith((ref) => Stream<bool>.value(true)),
        backendAvailableProvider.overrideWithValue(true),
        authStateProvider.overrideWith(
          (ref) => Stream<AppUser?>.value(
            const AppUser(
              id: 'preview',
              email: 'preview@monseeva.app',
              name: 'Kiral',
            ),
          ),
        ),
      ],
      child: const _WebPreviewApp(),
    ),
  );
}

class _WebPreviewApp extends StatelessWidget {
  const _WebPreviewApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Monseeva (Preview)',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const StartupGate(),
    );
  }
}
