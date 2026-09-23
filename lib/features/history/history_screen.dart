import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/rupiah_formatter.dart';
import '../../core/widgets/transaction_card.dart';
import '../../data/models.dart';
import '../transactions/input_sheet.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Transaction>> txAsync =
        ref.watch(allTransactionsProvider);
    final AsyncValue<List<Category>> catAsync =
        ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _header(),
            Expanded(
              child: txAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (Object e, _) =>
                    Center(child: Text('Error: $e')),
                data: (List<Transaction> tx) {
                  if (tx.isEmpty) return const _EmptyHistory();
                  final List<Category> cats =
                      catAsync.maybeWhen(
                    data: (List<Category> c) => c,
                    orElse: () => const <Category>[],
                  );
                  return _groupedList(context, ref, tx, cats);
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
          Text('Riwayat', style: AppTypography.pageTitle),
          const SizedBox(height: 2),
          Text(
            'Semua catatan transaksimu',
            style: AppTypography.body
                .copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _groupedList(
    BuildContext context,
    WidgetRef ref,
    List<Transaction> tx,
    List<Category> cats,
  ) {
    final Map<String, List<Transaction>> groups =
        <String, List<Transaction>>{};
    final DateFormat fmt = _safeDateFormat();

    for (final Transaction t in tx) {
      final String label = fmt.format(t.date);
      groups.putIfAbsent(label, () => <Transaction>[]).add(t);
    }

    final List<String> keys = groups.keys.toList();

    return ListView.builder(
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
                  Text(label, style: AppTypography.cardTitle.copyWith(fontSize: 14)),
                  Text(
                    RupiahFormatter.format(dayTotal.abs()),
                    style: AppTypography.smallLabel
                        .copyWith(color: AppColors.textSecondary),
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
            const Icon(
              Icons.receipt_long_outlined,
              size: 72,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppSpacing.base),
            Text(
              'Belum ada catatan nih',
              style: AppTypography.cardTitle,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Yuk mulai catat transaksi pertamamu!',
              style: AppTypography.body
                  .copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
