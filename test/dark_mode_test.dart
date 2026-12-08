import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:monseeva/core/providers.dart';
import 'package:monseeva/core/theme/app_colors.dart';
import 'package:monseeva/core/theme/app_theme.dart';
import 'package:monseeva/core/widgets/transaction_card.dart';
import 'package:monseeva/data/models.dart';
import 'package:monseeva/features/budget/budget_screen.dart';
import 'package:monseeva/features/dashboard/dashboard_screen.dart';
import 'package:monseeva/features/goals/goals_screen.dart';
import 'package:monseeva/features/history/history_screen.dart';
import 'package:monseeva/features/transactions/input_sheet.dart';

Category _cat(String id, String name, String icon, String color) {
  return Category(
    id: id,
    name: name,
    icon: icon,
    color: color,
    type: 'expense',
    isDefault: true,
    createdAt: DateTime(2025, 1, 1),
  );
}

List<Override> _overrides({
  required List<Category> cats,
  List<Transaction> tx = const <Transaction>[],
  List<Budget> budgets = const <Budget>[],
  List<Goal> goals = const <Goal>[],
}) {
  return <Override>[
    categoriesProvider.overrideWith((ref) => Stream.value(cats)),
    allCategoriesProvider.overrideWith((ref) => Stream.value(cats)),
    allTransactionsProvider.overrideWith((ref) => Stream.value(tx)),
    allBudgetsProvider.overrideWith((ref) => Stream.value(budgets)),
    allGoalsProvider.overrideWith((ref) => Stream.value(goals)),
  ];
}

Future<void> _pumpDark(
  WidgetTester tester,
  Widget home, {
  required List<Override> overrides,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: AppTheme.darkTheme,
        home: home,
      ),
    ),
  );
  await tester.pump();
}

Color? _scaffoldBackground(WidgetTester tester) {
  final Scaffold scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
  return scaffold.backgroundColor;
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  final List<Category> cats = <Category>[
    _cat('c1', 'Makan/Minum', '🍜', '#F2B84B'),
    _cat('c2', 'Transport', '🚌', '#4C6FFF'),
  ];
  final DateTime now = DateTime.now();
  final List<Transaction> tx = <Transaction>[
    Transaction(
      id: 't1',
      type: 'expense',
      amount: 25000,
      categoryId: 'c1',
      note: 'seblak',
      date: now,
      createdAt: now,
    ),
  ];
  final List<Budget> budgets = <Budget>[
    Budget(
      id: 'b1',
      categoryId: 'c1',
      amount: 500000,
      year: now.year,
      month: now.month,
    ),
  ];
  final List<Goal> goals = <Goal>[
    Goal(
      id: 'g1',
      name: 'Laptop',
      targetAmount: 8000000,
      savedAmount: 1000000,
      createdAt: now,
    ),
  ];

  testWidgets('dashboard memakai background gelap', (
    WidgetTester tester,
  ) async {
    await _pumpDark(
      tester,
      const DashboardScreen(),
      overrides: _overrides(cats: cats, tx: tx, budgets: budgets),
    );

    expect(_scaffoldBackground(tester), AppColors.darkBackground);
    expect(tester.takeException(), isNull);
  });

  testWidgets('riwayat memakai background gelap', (
    WidgetTester tester,
  ) async {
    await _pumpDark(
      tester,
      const HistoryScreen(),
      overrides: _overrides(cats: cats, tx: tx),
    );

    expect(_scaffoldBackground(tester), AppColors.darkBackground);
    expect(tester.takeException(), isNull);
  });

  testWidgets('budget memakai background gelap', (
    WidgetTester tester,
  ) async {
    await _pumpDark(
      tester,
      const BudgetScreen(),
      overrides: _overrides(cats: cats, tx: tx, budgets: budgets),
    );

    expect(_scaffoldBackground(tester), AppColors.darkBackground);
    expect(tester.takeException(), isNull);
  });

  testWidgets('target memakai background gelap', (
    WidgetTester tester,
  ) async {
    await _pumpDark(
      tester,
      const GoalsScreen(),
      overrides: _overrides(cats: cats, goals: goals),
    );

    expect(_scaffoldBackground(tester), AppColors.darkBackground);
    expect(tester.takeException(), isNull);
  });

  testWidgets('kartu transaksi memakai surface gelap', (
    WidgetTester tester,
  ) async {
    await _pumpDark(
      tester,
      Scaffold(
        body: TransactionCard(
          title: 'Makan/Minum',
          note: 'seblak',
          amount: 25000,
          date: now,
          isIncome: false,
          categoryIcon: '🍜',
        ),
      ),
      overrides: _overrides(cats: cats),
    );

    final Finder darkSurface = find.byWidgetPredicate(
      (Widget widget) =>
          widget is Container &&
          widget.decoration is BoxDecoration &&
          (widget.decoration! as BoxDecoration).color ==
              AppColors.darkSurface,
    );
    expect(darkSurface, findsOneWidget);
  });

  testWidgets('input sheet memakai surface gelap', (
    WidgetTester tester,
  ) async {
    await _pumpDark(
      tester,
      const _SheetLauncher(),
      overrides: _overrides(cats: cats),
    );

    await tester.tap(find.text('Buka input'));
    await tester.pumpAndSettle();

    final Finder darkSurface = find.byWidgetPredicate(
      (Widget widget) =>
          widget is Container &&
          widget.decoration is BoxDecoration &&
          (widget.decoration! as BoxDecoration).color ==
              AppColors.darkSurface,
    );
    expect(darkSurface, findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

class _SheetLauncher extends ConsumerWidget {
  const _SheetLauncher();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () => showTransactionInputSheet(context, ref),
          child: const Text('Buka input'),
        ),
      ),
    );
  }
}
