import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/insight_engine.dart';
import '../../core/providers.dart';
import '../../core/summary_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_context.dart';
import '../../core/widgets/donut_breakdown.dart';
import '../../core/widgets/hero_balance_card.dart';
import '../../core/widgets/insight_card.dart';
import '../../core/widgets/metric_card.dart';
import '../../core/widgets/pill_toggle.dart';
import '../../data/models.dart';
import '../settings/settings_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MonthSummary summary = ref.watch(monthSummaryProvider);
    final List<Insight> insights = ref.watch(insightsProvider);
    final AsyncValue<List<Category>> catAsync =
        ref.watch(allCategoriesProvider);
    final AsyncValue<List<Transaction>> txAsync =
        ref.watch(allTransactionsProvider);
    final MonthKey key = ref.watch(selectedMonthProvider);

    final String subtitle =
        key.year == DateTime.now().year && key.month == DateTime.now().month
            ? 'Sisa ${summary.daysLeftInMonth} hari lagi bulan ini'
            : 'Ringkasan bulan yang dipilih';

    return Scaffold(
      backgroundColor: context.appBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            100,
          ),
          children: [
            _header(context, ref, subtitle),
            const SizedBox(height: AppSpacing.lg),
            HeroBalanceCard(amount: summary.dailySafe, subtitle: subtitle),
            const SizedBox(height: AppSpacing.base),
            if (insights.isNotEmpty) ...[
              InsightCard(insights: insights),
              const SizedBox(height: AppSpacing.base),
            ],
            Row(
              children: [
                Expanded(
                  child: MetricCard(
                    label: 'Total Masuk',
                    amount: summary.income,
                    isIncome: true,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: MetricCard(
                    label: 'Total Keluar',
                    amount: summary.expense,
                    isIncome: false,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.base),
            PillToggle(
              options: const ['Bulan Ini', 'Bulan Lalu'],
              selectedIndex: _monthToggleIndex(key),
              onSelected: (int i) {
                final DateTime now = DateTime.now();
                if (i == 0) {
                  ref.read(selectedMonthProvider.notifier).state =
                      MonthKey(now.year, now.month);
                } else {
                  final DateTime prev = DateTime(now.year, now.month - 1, 1);
                  ref.read(selectedMonthProvider.notifier).state =
                      MonthKey(prev.year, prev.month);
                }
              },
            ),
            const SizedBox(height: AppSpacing.base),
            catAsync.when(
              loading: () => const _LoadingBox(),
              error: (Object e, _) => _ErrorBox(message: '$e'),
              data: (List<Category> cats) => txAsync.when(
                loading: () => const _LoadingBox(),
                error: (Object e, __) => _ErrorBox(message: '$e'),
                data: (List<Transaction> tx) => DonutBreakdown(
                  data: _buildSlices(tx, cats, key),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, WidgetRef ref, String subtitle) {
    final String name = ref.watch(userNameProvider);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name.isEmpty ? 'Hai!' : 'Hai, $name!',
                style: AppTypography.pageTitle,
              ),
              const SizedBox(height: 2),
              Text(
                'Yuk atur uangmu hari ini',
                style: AppTypography.body
                    .copyWith(color: context.appTextSecondary),
              ),
            ],
          ),
        ),
        Material(
          color: context.appPrimaryLight,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const SettingsScreen(),
              ),
            ),
            child: const Padding(
              padding: EdgeInsets.all(10),
              child: Icon(
                Icons.settings_outlined,
                color: AppColors.primary,
                size: 24,
              ),
            ),
          ),
        ),
      ],
    );
  }

  int _monthToggleIndex(MonthKey key) {
    final DateTime now = DateTime.now();
    if (key.year == now.year && key.month == now.month) return 0;
    return 1;
  }

  List<DonutSlice> _buildSlices(
    List<Transaction> tx,
    List<Category> cats,
    MonthKey key,
  ) {
    final Map<String, int> byCat = <String, int>{};
    for (final Transaction t in tx) {
      if (t.type != 'expense') continue;
      if (t.date.year != key.year || t.date.month != key.month) continue;
      byCat[t.categoryId] = (byCat[t.categoryId] ?? 0) + t.amount;
    }

    final List<DonutSlice> slices = <DonutSlice>[];
    byCat.forEach((String catId, int amount) {
      final Category? cat =
          cats.where((Category c) => c.id == catId).firstOrNull;
      slices.add(
        DonutSlice(
          name: cat?.name ?? 'Lainnya',
          amount: amount,
          color: _hexToColor(cat?.color ?? '#9CA3AF'),
        ),
      );
    });
    slices.sort((DonutSlice a, DonutSlice b) => b.amount.compareTo(a.amount));
    return slices;
  }

  Color _hexToColor(String hex) {
    final String cleaned = hex.replaceAll('#', '');
    return Color(int.parse('FF$cleaned', radix: 16));
  }
}

class _LoadingBox extends StatelessWidget {
  const _LoadingBox();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 200,
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final String message;

  const _ErrorBox({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Text('Terjadi kesalahan: $message'),
    );
  }
}
