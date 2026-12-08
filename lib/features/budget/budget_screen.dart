import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/summary_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_context.dart';
import '../../core/utils/rupiah_formatter.dart';
import '../../core/widgets/budget_progress_card.dart';
import '../../core/widgets/pill_toggle.dart';
import '../../data/models.dart';
import 'set_budget_sheet.dart';

/// Layar pengaturan & pemantauan budget bulanan per kategori.
class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MonthKey key = ref.watch(selectedMonthProvider);
    final List<BudgetStatus> statuses = ref.watch(budgetStatusProvider);
    final AsyncValue<List<Category>> catAsync = ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: context.appBackground,
      body: SafeArea(
        child: Column(
          children: [
            _header(context),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  100,
                ),
                children: [
                  PillToggle(
                    options: const ['Bulan Ini', 'Bulan Lalu'],
                    selectedIndex: _monthToggleIndex(key),
                    onSelected: (int i) => _onToggle(ref, i),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  if (statuses.isNotEmpty) _overviewCard(context, statuses),
                  if (statuses.isNotEmpty)
                    const SizedBox(height: AppSpacing.base),
                  if (statuses.isEmpty)
                    _emptyState(context)
                  else
                    ...statuses.map(
                      (BudgetStatus s) => Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSpacing.md,
                        ),
                        child: BudgetProgressCard(
                          status: s,
                          onTap: () => showSetBudgetSheet(
                            context,
                            ref,
                            s.category,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.sm),
                  catAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (Object e, _) => Text('Error: $e'),
                    data: (List<Category> cats) => _addBudgetSection(
                      context,
                      ref,
                      cats,
                      statuses,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onToggle(WidgetRef ref, int i) {
    final DateTime now = DateTime.now();
    if (i == 0) {
      ref.read(selectedMonthProvider.notifier).state =
          MonthKey(now.year, now.month);
    } else {
      final DateTime prev = DateTime(now.year, now.month - 1, 1);
      ref.read(selectedMonthProvider.notifier).state =
          MonthKey(prev.year, prev.month);
    }
  }

  int _monthToggleIndex(MonthKey key) {
    final DateTime now = DateTime.now();
    if (key.year == now.year && key.month == now.month) return 0;
    return 1;
  }

  Widget _header(BuildContext context) {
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
          const Text('Budget', style: AppTypography.pageTitle),
          const SizedBox(height: 2),
          Text(
            'Atur batas pengeluaran per kategori',
            style: AppTypography.body.copyWith(color: context.appTextSecondary),
          ),
        ],
      ),
    );
  }

  /// Ringkasan total limit vs total terpakai.
  Widget _overviewCard(BuildContext context, List<BudgetStatus> statuses) {
    final int totalLimit = statuses.fold<int>(
      0,
      (int sum, BudgetStatus s) => sum + s.limit,
    );
    final int totalSpent = statuses.fold<int>(
      0,
      (int sum, BudgetStatus s) => sum + s.spent,
    );
    final double ratio = totalLimit > 0 ? totalSpent / totalLimit : 0;
    final Color color = budgetColorForRatio(ratio);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total terpakai',
            style: AppTypography.smallLabel
                .copyWith(color: context.appTextSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            RupiahFormatter.format(totalSpent),
            style: AppTypography.amountDisplay
                .copyWith(color: context.appTextPrimary),
          ),
          const SizedBox(height: 2),
          Text(
            'dari ${RupiahFormatter.format(totalLimit)}',
            style: AppTypography.smallLabel
                .copyWith(color: context.appTextSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
            child: LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: context.appBorder,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  /// Bagian untuk menambah budget kategori yang belum punya limit.
  Widget _addBudgetSection(
    BuildContext context,
    WidgetRef ref,
    List<Category> cats,
    List<BudgetStatus> statuses,
  ) {
    final Set<String> used =
        statuses.map((BudgetStatus s) => s.category.id).toSet();
    final List<Category> available = cats
        .where((Category c) => c.type == 'expense' && !used.contains(c.id))
        .toList();

    if (available.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Tambah budget kategori',
          style: AppTypography.cardTitle.copyWith(fontSize: 14),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: available.map((Category c) {
            return ActionChip(
              avatar: Text(c.icon),
              label: Text(c.name),
              onPressed: () => showSetBudgetSheet(context, ref, c),
              backgroundColor: context.appPrimaryLight,
              labelStyle:
                  AppTypography.smallLabel.copyWith(color: AppColors.primary),
              side: BorderSide.none,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _emptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.x2xl),
      decoration: BoxDecoration(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: context.appPrimaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.savings_outlined,
              color: AppColors.primary,
              size: 30,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text('Belum ada budget', style: AppTypography.cardTitle),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Yuk tentukan batas pengeluaranmu supaya lebih tenang',
            style: AppTypography.body.copyWith(color: context.appTextSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
