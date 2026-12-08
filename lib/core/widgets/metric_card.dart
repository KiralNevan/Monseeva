import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import '../utils/rupiah_formatter.dart';

/// Kartu metrik dengan label, angka besar, dan badge tren.
class MetricCard extends StatelessWidget {
  final String label;
  final int amount;
  final double? trendPercent;
  final bool isIncome;

  const MetricCard({
    super.key,
    required this.label,
    required this.amount,
    this.trendPercent,
    required this.isIncome,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.base),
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
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.smallLabel
                .copyWith(color: context.appTextSecondary),
          ),
          const SizedBox(height: AppSpacing.base),
          Text(
            RupiahFormatter.format(amount),
            style: AppTypography.amountDisplay
                .copyWith(color: context.appTextPrimary),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (trendPercent != null && trendPercent != 0)
            _TrendBadge(percent: trendPercent!, isIncomeType: isIncome),
        ],
      ),
    );
  }
}

class _TrendBadge extends StatelessWidget {
  final double percent;
  final bool isIncomeType;

  const _TrendBadge({required this.percent, required this.isIncomeType});

  @override
  Widget build(BuildContext context) {
    // Income naik = bagus, expense naik = kurang bagus.
    final bool isGood = isIncomeType ? percent > 0 : percent < 0;
    final Color color =
        isGood ? AppColors.trendGoodGreen : AppColors.trendBadRed;
    final IconData dir =
        percent > 0 ? Icons.arrow_upward : Icons.arrow_downward;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(dir, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            '${percent.abs().toStringAsFixed(0)}%',
            style: AppTypography.trendBadge.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
