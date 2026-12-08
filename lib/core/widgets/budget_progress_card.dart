import 'package:flutter/material.dart';

import '../summary_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import '../utils/rupiah_formatter.dart';
import 'category_avatar.dart';

/// Warna indikator budget sesuai pemakaian:
/// hijau <80%, oranye 80-100%, merah >100%.
Color budgetColorForRatio(double ratio) {
  if (ratio > 1.0) return AppColors.dangerRed;
  if (ratio >= 0.8) return AppColors.warningOrange;
  return AppColors.incomeGreen;
}

/// Kartu status satu budget kategori: progress bar + nominal.
class BudgetProgressCard extends StatelessWidget {
  final BudgetStatus status;
  final VoidCallback? onTap;

  const BudgetProgressCard({
    super.key,
    required this.status,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = budgetColorForRatio(status.ratio);
    // Bar maksimal penuh; kalau over budget tetap 100% (penuh) tapi merah.
    final double barValue = status.ratio.clamp(0.0, 1.0);

    return Material(
      color: context.appSurface,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.base),
          decoration: BoxDecoration(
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
              Row(
                children: [
                  CategoryAvatar(
                    icon: status.category.icon,
                    colorOverride: _hexToColor(status.category.color),
                    size: 32,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      status.category.name,
                      style: AppTypography.cardTitle.copyWith(fontSize: 14),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _PercentBadge(percent: status.percent, color: color),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                child: LinearProgressIndicator(
                  value: barValue,
                  minHeight: 8,
                  backgroundColor: context.appBorder,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${RupiahFormatter.format(status.spent)} dari '
                    '${RupiahFormatter.format(status.limit)}',
                    style: AppTypography.smallLabel
                        .copyWith(color: context.appTextSecondary),
                  ),
                  Text(
                    status.remaining >= 0
                        ? 'Sisa ${RupiahFormatter.format(status.remaining)}'
                        : 'Lewat ${RupiahFormatter.format(-status.remaining)}',
                    style: AppTypography.smallLabel.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _hexToColor(String hex) {
    final String cleaned = hex.replaceAll('#', '');
    return Color(int.parse('FF$cleaned', radix: 16));
  }
}

class _PercentBadge extends StatelessWidget {
  final int percent;
  final Color color;

  const _PercentBadge({required this.percent, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
      ),
      child: Text(
        '$percent%',
        style: AppTypography.trendBadge.copyWith(color: color),
      ),
    );
  }
}
