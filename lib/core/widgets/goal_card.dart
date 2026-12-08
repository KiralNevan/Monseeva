import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import '../utils/rupiah_formatter.dart';

/// Kartu satu goal (target tabungan): ikon, nama, progress bar, nominal.
class GoalCard extends StatelessWidget {
  final Goal goal;
  final VoidCallback? onTap;

  const GoalCard({
    super.key,
    required this.goal,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = _hexToColor(goal.color);
    final double barValue = goal.ratio.clamp(0.0, 1.0);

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
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      goal.icon,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goal.name,
                          style: AppTypography.cardTitle.copyWith(fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (goal.deadline != null)
                          Text(
                            'Target: ${_formatDate(goal.deadline!)}',
                            style: AppTypography.smallLabel
                                .copyWith(color: context.appTextSecondary),
                          ),
                      ],
                    ),
                  ),
                  _PercentBadge(
                    percent: goal.percent,
                    color: color,
                    completed: goal.isCompleted,
                  ),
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
                    '${RupiahFormatter.format(goal.savedAmount)} / '
                    '${RupiahFormatter.format(goal.targetAmount)}',
                    style: AppTypography.smallLabel
                        .copyWith(color: context.appTextSecondary),
                  ),
                  Text(
                    goal.isCompleted
                        ? 'Tercapai 🎉'
                        : 'Kurang ${RupiahFormatter.format(goal.remaining)}',
                    style: AppTypography.smallLabel.copyWith(
                      color: goal.isCompleted ? AppColors.incomeGreen : color,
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

  String _formatDate(DateTime date) {
    const List<String> months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

class _PercentBadge extends StatelessWidget {
  final int percent;
  final Color color;
  final bool completed;

  const _PercentBadge({
    required this.percent,
    required this.color,
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    final Color c = completed ? AppColors.incomeGreen : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
      ),
      child: Text(
        '$percent%',
        style: AppTypography.trendBadge.copyWith(color: c),
      ),
    );
  }
}
