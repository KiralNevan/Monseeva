import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/rupiah_formatter.dart';
import '../../core/widgets/goal_card.dart';
import '../../data/models.dart';
import 'add_goal_sheet.dart';

/// Layar target tabungan (goals).
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Goal>> goalsAsync = ref.watch(allGoalsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _header(context, ref),
            Expanded(
              child: goalsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (Object e, _) =>
                    Center(child: Text('Terjadi kesalahan: $e')),
                data: (List<Goal> goals) {
                  if (goals.isEmpty) {
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        0,
                        AppSpacing.lg,
                        100,
                      ),
                      children: [_emptyState()],
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      100,
                    ),
                    children: [
                      _summaryCard(goals),
                      const SizedBox(height: AppSpacing.base),
                      ...goals.map(
                        (Goal g) => Padding(
                          padding:
                              const EdgeInsets.only(bottom: AppSpacing.md),
                          child: GoalCard(
                            goal: g,
                            onTap: () =>
                                showAddGoalSheet(context, ref, existing: g),
                          ),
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

  Widget _header(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Target', style: AppTypography.pageTitle),
                const SizedBox(height: 2),
                Text(
                  'Wujudkan impianmu sedikit demi sedikit',
                  style: AppTypography.body
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => showAddGoalSheet(context, ref),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.base,
                vertical: AppSpacing.md,
              ),
            ),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Buat'),
          ),
        ],
      ),
    );
  }

  /// Ringkasan total target vs total terkumpul.
  Widget _summaryCard(List<Goal> goals) {
    final int totalTarget = goals.fold<int>(
      0,
      (int sum, Goal g) => sum + g.targetAmount,
    );
    final int totalSaved = goals.fold<int>(
      0,
      (int sum, Goal g) => sum + g.savedAmount,
    );
    final double ratio = totalTarget > 0 ? totalSaved / totalTarget : 0;
    final int percent = (ratio * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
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
            'Total terkumpul',
            style: AppTypography.smallLabel
                .copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            RupiahFormatter.format(totalSaved),
            style: AppTypography.amountDisplay
                .copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 2),
          Text(
            'dari ${RupiahFormatter.format(totalTarget)} • $percent%',
            style: AppTypography.smallLabel
                .copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
            child: LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: AppColors.borderLight,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.x2xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.flag_outlined,
              color: AppColors.primary,
              size: 30,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text('Belum ada target', style: AppTypography.cardTitle),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Buat target tabungan pertamamu, misalnya beli laptop atau dana '
            'liburan',
            style: AppTypography.body
                .copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
