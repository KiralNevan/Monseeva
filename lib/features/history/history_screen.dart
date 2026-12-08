import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_context.dart';
import '../../core/utils/rupiah_formatter.dart';
import '../../core/utils/transaction_filter.dart';
import '../../core/widgets/transaction_card.dart';
import '../../data/models.dart';
import '../transactions/input_sheet.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  int? _filterYear;
  int? _filterMonth;
  String? _filterCategoryId;

  void _resetFilters() {
    setState(() {
      _filterYear = null;
      _filterMonth = null;
      _filterCategoryId = null;
    });
  }

  Future<void> _refresh() async {
    ref.invalidate(allTransactionsProvider);
    ref.invalidate(allCategoriesProvider);
    try {
      await ref.read(allTransactionsProvider.future);
    } catch (_) {
      // Error sudah ditangani state AsyncValue di build.
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Transaction>> txAsync =
        ref.watch(allTransactionsProvider);
    final AsyncValue<List<Category>> catAsync =
        ref.watch(allCategoriesProvider);

    return Scaffold(
      backgroundColor: context.appBackground,
      body: SafeArea(
        child: Column(
          children: [
            _header(),
            Expanded(
              child: txAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (Object e, _) => Center(child: Text('Error: $e')),
                data: (List<Transaction> tx) {
                  if (tx.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 420, child: _EmptyHistory()),
                        ],
                      ),
                    );
                  }

                  final List<Category> cats = catAsync.maybeWhen(
                    data: (List<Category> c) => c,
                    orElse: () => const <Category>[],
                  );
                  final List<DateTime> months = availableMonths(tx);
                  final bool monthValid = _filterYear != null &&
                      _filterMonth != null &&
                      months.any(
                        (DateTime m) =>
                            m.year == _filterYear && m.month == _filterMonth,
                      );
                  final bool categoryValid = _filterCategoryId != null &&
                      cats.any((Category c) => c.id == _filterCategoryId);
                  final List<Transaction> filtered = filterTransactions(
                    tx,
                    year: monthValid ? _filterYear : null,
                    month: monthValid ? _filterMonth : null,
                    categoryId: categoryValid ? _filterCategoryId : null,
                  );

                  return Column(
                    children: [
                      _filterBar(months, cats),
                      Expanded(
                        child: filtered.isEmpty
                            ? RefreshIndicator(
                                onRefresh: _refresh,
                                child: ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  children: [
                                    _EmptyFilter(onReset: _resetFilters),
                                  ],
                                ),
                              )
                            : _groupedList(
                                context,
                                ref,
                                filtered,
                                cats,
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Riwayat', style: AppTypography.pageTitle),
          const SizedBox(height: 2),
          Text(
            'Semua catatan transaksimu',
            style: AppTypography.body.copyWith(color: context.appTextSecondary),
          ),
        ],
      ),
    );
  }

  Widget _filterBar(List<DateTime> months, List<Category> cats) {
    final bool monthValid = _filterYear != null &&
        _filterMonth != null &&
        months.any(
          (DateTime m) => m.year == _filterYear && m.month == _filterMonth,
        );
    final String monthValue =
        monthValid ? monthKey(DateTime(_filterYear!, _filterMonth!)) : 'all';
    final bool categoryValid = _filterCategoryId != null &&
        cats.any((Category c) => c.id == _filterCategoryId);
    final String categoryValue = categoryValid ? _filterCategoryId! : 'all';

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: _filterShell(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  key: const Key('history_month_filter'),
                  value: monthValue,
                  isExpanded: true,
                  icon: const Icon(Icons.expand_more, size: 18),
                  style: AppTypography.smallLabel
                      .copyWith(color: context.appTextPrimary),
                  items: <DropdownMenuItem<String>>[
                    const DropdownMenuItem<String>(
                      value: 'all',
                      child: Text('Semua bulan'),
                    ),
                    for (final DateTime month in months)
                      DropdownMenuItem<String>(
                        value: monthKey(month),
                        child: Text(
                          _monthLabel(month),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (String? value) {
                    if (value == null) return;
                    setState(() {
                      if (value == 'all') {
                        _filterYear = null;
                        _filterMonth = null;
                      } else {
                        final List<String> parts = value.split('-');
                        _filterYear = int.parse(parts[0]);
                        _filterMonth = int.parse(parts[1]);
                      }
                    });
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _filterShell(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  key: const Key('history_category_filter'),
                  value: categoryValue,
                  isExpanded: true,
                  icon: const Icon(Icons.expand_more, size: 18),
                  style: AppTypography.smallLabel
                      .copyWith(color: context.appTextPrimary),
                  items: <DropdownMenuItem<String>>[
                    const DropdownMenuItem<String>(
                      value: 'all',
                      child: Text('Semua kategori'),
                    ),
                    for (final Category cat in cats)
                      DropdownMenuItem<String>(
                        value: cat.id,
                        child: Text(
                          cat.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (String? value) {
                    if (value == null) return;
                    setState(() {
                      _filterCategoryId = value == 'all' ? null : value;
                    });
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterShell({required Widget child}) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
        border: Border.all(color: context.appBorder),
      ),
      child: child,
    );
  }

  Widget _groupedList(
    BuildContext context,
    WidgetRef ref,
    List<Transaction> tx,
    List<Category> cats,
  ) {
    final Map<String, List<Transaction>> groups = <String, List<Transaction>>{};
    final DateFormat fmt = _safeDateFormat();

    for (final Transaction t in tx) {
      final String label = fmt.format(t.date);
      groups.putIfAbsent(label, () => <Transaction>[]).add(t);
    }

    final List<String> keys = groups.keys.toList();

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          100,
        ),
        itemCount: keys.length,
        itemBuilder: (BuildContext context, int i) {
          final String label = keys[i];
          final List<Transaction> items = groups[label]!;
          final int dayTotal = items.fold<int>(
            0,
            (int sum, Transaction t) =>
                sum + (t.type == 'expense' ? t.amount : -t.amount),
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      label,
                      style: AppTypography.cardTitle.copyWith(fontSize: 14),
                    ),
                    Text(
                      RupiahFormatter.format(dayTotal.abs()),
                      style: AppTypography.smallLabel
                          .copyWith(color: context.appTextSecondary),
                    ),
                  ],
                ),
              ),
              ...items.map((Transaction t) {
                final Category? cat = cats
                    .where((Category c) => c.id == t.categoryId)
                    .firstOrNull;
                return Dismissible(
                  key: ValueKey<String>(t.id),
                  direction: DismissDirection.endToStart,
                  background: _deleteBackground(),
                  confirmDismiss: (_) => _confirmDelete(context),
                  onDismissed: (_) {
                    ref.read(transactionRepositoryProvider).softDelete(t.id);
                  },
                  child: TransactionCard(
                    title: cat?.name ?? 'Lainnya',
                    note: t.note,
                    amount: t.amount,
                    date: t.date,
                    isIncome: t.type == 'income',
                    categoryIcon: cat?.icon ?? '⚪',
                    categoryColor: _hex(cat?.color),
                    onTap: () => showTransactionInputSheet(
                      context,
                      ref,
                      editing: t,
                    ),
                  ),
                );
              }),
              const SizedBox(height: AppSpacing.sm),
            ],
          );
        },
      ),
    );
  }

  Widget _deleteBackground() {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.dangerRed,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: const Icon(Icons.delete_outline, color: Colors.white),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: const Text('Tindakan ini tidak bisa dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppColors.dangerRed),
            ),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Color? _hex(String? hex) {
    if (hex == null) return null;
    return Color(int.parse('FF${hex.replaceAll('#', '')}', radix: 16));
  }

  String _monthLabel(DateTime month) {
    final DateFormat fmt = _safeMonthFormat();
    final String raw = fmt.format(month);
    return '${raw[0].toUpperCase()}${raw.substring(1)}';
  }

  DateFormat _safeMonthFormat() {
    try {
      return DateFormat('MMMM yyyy', 'id_ID');
    } catch (_) {
      return DateFormat('MMMM yyyy', 'en_US');
    }
  }

  /// Formatter tanggal yang aman: fallback ke format manual
  /// kalau locale id_ID belum ter-initialize.
  DateFormat _safeDateFormat() {
    try {
      return DateFormat('EEEE, d MMMM yyyy', 'id_ID');
    } catch (_) {
      return DateFormat('EEEE, d MMMM yyyy', 'en_US');
    }
  }
}

class _EmptyFilter extends StatelessWidget {
  final VoidCallback onReset;

  const _EmptyFilter({required this.onReset});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.x2xl),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.x2xl),
          Icon(
            Icons.filter_alt_off_outlined,
            size: 56,
            color: context.appTextSecondary,
          ),
          const SizedBox(height: AppSpacing.base),
          const Text(
            'Belum ada transaksi di filter ini',
            style: AppTypography.cardTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Coba pilih bulan atau kategori lain.',
            style: AppTypography.body.copyWith(color: context.appTextSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.base),
          TextButton(
            onPressed: onReset,
            child: const Text('Reset filter'),
          ),
        ],
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.x2xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 72,
              color: context.appTextSecondary,
            ),
            const SizedBox(height: AppSpacing.base),
            const Text(
              'Belum ada catatan nih',
              style: AppTypography.cardTitle,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Yuk mulai catat transaksi pertamamu!',
              style:
                  AppTypography.body.copyWith(color: context.appTextSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
