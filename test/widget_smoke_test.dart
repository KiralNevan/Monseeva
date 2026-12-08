import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:monseeva/core/providers.dart';
import 'package:monseeva/core/theme/app_theme.dart';
import 'package:monseeva/data/models.dart';
import 'package:monseeva/features/budget/budget_screen.dart';
import 'package:monseeva/features/dashboard/dashboard_screen.dart';
import 'package:monseeva/features/history/history_screen.dart';

Category _cat(String id, String name, String icon, String color) => Category(
      id: id,
      name: name,
      icon: icon,
      color: color,
      type: 'expense',
      isDefault: true,
      isArchived: false,
      createdAt: DateTime(2025, 1, 1),
    );

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  final List<Category> cats = [
    _cat('c1', 'Makan/Minum', '🍜', '#F2B84B'),
    _cat('c2', 'Transport', '🚌', '#4C6FFF'),
  ];

  testWidgets('Dashboard merender tanpa error', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          categoriesProvider.overrideWith((ref) => Stream.value(cats)),
          allCategoriesProvider.overrideWith((ref) => Stream.value(cats)),
          allTransactionsProvider
              .overrideWith((ref) => Stream.value(<Transaction>[])),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const DashboardScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Hai!'), findsOneWidget);
    expect(find.text('Uang aman hari ini'), findsOneWidget);
    expect(find.text('Total Masuk'), findsOneWidget);
    expect(find.text('Total Keluar'), findsOneWidget);
  });

  testWidgets('Riwayat menampilkan empty state', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          categoriesProvider.overrideWith((ref) => Stream.value(cats)),
          allCategoriesProvider.overrideWith((ref) => Stream.value(cats)),
          allTransactionsProvider
              .overrideWith((ref) => Stream.value(<Transaction>[])),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const HistoryScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Belum ada catatan nih'), findsOneWidget);
  });

  testWidgets('Riwayat menampilkan transaksi', (WidgetTester tester) async {
    final List<Transaction> tx = [
      Transaction(
        id: 't1',
        type: 'expense',
        amount: 25000,
        categoryId: 'c1',
        note: 'seblak',
        date: DateTime.now(),
        createdAt: DateTime.now(),
        syncStatus: 'local',
      ),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          categoriesProvider.overrideWith((ref) => Stream.value(cats)),
          allCategoriesProvider.overrideWith((ref) => Stream.value(cats)),
          allTransactionsProvider.overrideWith((ref) => Stream.value(tx)),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const HistoryScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Makan/Minum'), findsOneWidget);
    expect(find.text('-Rp 25.000'), findsOneWidget);
  });

  // Regression: dulu crash "Invalid argument(s): 0" karena
  // int.clamp(0, balance) saat balance negatif (pengeluaran tanpa pemasukan).
  testWidgets(
    'Dashboard tidak crash saat pengeluaran lebih besar dari pemasukan',
    (WidgetTester tester) async {
      final List<Transaction> tx = [
        Transaction(
          id: 't1',
          type: 'expense',
          amount: 25000,
          categoryId: 'c1',
          note: 'seblak',
          date: DateTime.now(),
          createdAt: DateTime.now(),
          syncStatus: 'local',
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            categoriesProvider.overrideWith((ref) => Stream.value(cats)),
            allCategoriesProvider.overrideWith((ref) => Stream.value(cats)),
            allTransactionsProvider.overrideWith((ref) => Stream.value(tx)),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const DashboardScreen(),
          ),
        ),
      );
      await tester.pump();

      // Tidak boleh ada exception sama sekali.
      expect(tester.takeException(), isNull);
      // Saldo negatif -> uang aman hari ini harus Rp 0, bukan crash.
      expect(find.text('Uang aman hari ini'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(Scaffold),
          matching: find.textContaining('Rp 0'),
        ),
        findsWidgets,
      );
    },
  );

  // === Budget ===

  testWidgets('Budget menampilkan empty state tanpa budget', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          categoriesProvider.overrideWith((ref) => Stream.value(cats)),
          allCategoriesProvider.overrideWith((ref) => Stream.value(cats)),
          allTransactionsProvider
              .overrideWith((ref) => Stream.value(<Transaction>[])),
          allBudgetsProvider.overrideWith((ref) => Stream.value(<Budget>[])),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const BudgetScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Belum ada budget'), findsOneWidget);
  });

  testWidgets('Budget menampilkan kartu progress dengan persentase & warna', (
    WidgetTester tester,
  ) async {
    final DateTime now = DateTime.now();
    final List<Transaction> tx = [
      Transaction(
        id: 't1',
        type: 'expense',
        amount: 500000,
        categoryId: 'c1',
        note: '',
        date: now,
        createdAt: now,
      ),
    ];
    final List<Budget> budgets = [
      Budget(
        id: 'b1',
        categoryId: 'c1',
        amount: 500000,
        year: now.year,
        month: now.month,
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          categoriesProvider.overrideWith((ref) => Stream.value(cats)),
          allCategoriesProvider.overrideWith((ref) => Stream.value(cats)),
          allTransactionsProvider.overrideWith((ref) => Stream.value(tx)),
          allBudgetsProvider.overrideWith((ref) => Stream.value(budgets)),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const BudgetScreen(),
        ),
      ),
    );
    await tester.pump();

    // 500rb dari 500rb = 100% pemakaian.
    expect(find.textContaining('100%'), findsWidgets);
    expect(find.textContaining('dari'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
