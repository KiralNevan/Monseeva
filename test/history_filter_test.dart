import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:monseeva/core/providers.dart';
import 'package:monseeva/core/theme/app_theme.dart';
import 'package:monseeva/core/utils/transaction_filter.dart';
import 'package:monseeva/data/models.dart';
import 'package:monseeva/features/history/history_screen.dart';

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

Transaction _tx({
  required String id,
  required String note,
  required String categoryId,
  required DateTime date,
}) {
  return Transaction(
    id: id,
    type: 'expense',
    amount: 25000,
    categoryId: categoryId,
    note: note,
    date: date,
    createdAt: date,
  );
}

String _monthLabel(DateTime month) {
  final String raw = DateFormat('MMMM yyyy', 'id_ID').format(month);
  return '${raw[0].toUpperCase()}${raw.substring(1)}';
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
  final DateTime current = DateTime(now.year, now.month, 10, 12);
  final DateTime previous = DateTime(now.year, now.month - 1, 10, 12);

  final List<Transaction> tx = <Transaction>[
    _tx(
      id: 't1',
      note: 'seblak',
      categoryId: 'c1',
      date: current,
    ),
    _tx(
      id: 't2',
      note: 'ojek',
      categoryId: 'c2',
      date: previous,
    ),
  ];

  Future<void> pumpHistory(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          allCategoriesProvider.overrideWith(
            (ref) => Stream.value(cats),
          ),
          categoriesProvider.overrideWith(
            (ref) => Stream.value(cats),
          ),
          allTransactionsProvider.overrideWith(
            (ref) => Stream.value(tx),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const HistoryScreen(),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('riwayat bisa difilter per bulan', (WidgetTester tester) async {
    await pumpHistory(tester);

    expect(find.textContaining('seblak'), findsOneWidget);
    expect(find.textContaining('ojek'), findsOneWidget);

    await tester.tap(find.byKey(const Key('history_month_filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_monthLabel(previous)).last);
    await tester.pumpAndSettle();

    expect(find.textContaining('ojek'), findsOneWidget);
    expect(find.textContaining('seblak'), findsNothing);
  });

  testWidgets('riwayat bisa difilter per kategori',
      (WidgetTester tester) async {
    await pumpHistory(tester);

    await tester.tap(find.byKey(const Key('history_category_filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transport').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('ojek'), findsOneWidget);
    expect(find.textContaining('seblak'), findsNothing);
  });

  testWidgets('filter yang tidak menemukan data menampilkan reset', (
    WidgetTester tester,
  ) async {
    await pumpHistory(tester);

    // Bulan ini hanya punya transaksi kategori Makan/Minum, jadi kombinasi
    // bulan ini + Transport pasti kosong.
    await tester.tap(find.byKey(const Key('history_month_filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_monthLabel(current)).last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('history_category_filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transport').last);
    await tester.pumpAndSettle();

    expect(find.text('Belum ada transaksi di filter ini'), findsOneWidget);

    await tester.tap(find.text('Reset filter'));
    await tester.pumpAndSettle();

    expect(find.textContaining('seblak'), findsOneWidget);
    expect(find.textContaining('ojek'), findsOneWidget);
  });

  test('monthKey helper tersedia untuk layar riwayat', () {
    expect(monthKey(current), isNotEmpty);
  });
}
