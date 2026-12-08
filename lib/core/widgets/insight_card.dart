import 'package:flutter/material.dart';

import '../insight_engine.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';

/// Kartu daftar insight otomatis di dashboard.
///
/// Menampilkan paling banyak beberapa insight teratas agar tidak memenuhi
/// layar. Kalau kosong, widget tidak menampilkan apa pun.
class InsightCard extends StatelessWidget {
  final List<Insight> insights;

  /// Jumlah maksimum insight yang ditampilkan.
  final int maxItems;

  const InsightCard({
    super.key,
    required this.insights,
    this.maxItems = 3,
  });

  @override
  Widget build(BuildContext context) {
    if (insights.isEmpty) return const SizedBox.shrink();
    final List<Insight> shown =
        insights.length > maxItems ? insights.sublist(0, maxItems) : insights;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.auto_awesome,
                size: 18,
                color: AppColors.primary,
              ),
              SizedBox(width: AppSpacing.sm),
              Text('Insight untukmu', style: AppTypography.cardTitle),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (int i = 0; i < shown.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.md),
            _InsightTile(insight: shown[i]),
          ],
        ],
      ),
    );
  }
}

class _InsightTile extends StatelessWidget {
  final Insight insight;

  const _InsightTile({required this.insight});

  @override
  Widget build(BuildContext context) {
    final Color color = InsightEngine.colorFor(insight.tone);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(insight.icon, size: 20, color: color),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                insight.title,
                style: AppTypography.cardTitle.copyWith(fontSize: 14),
              ),
              const SizedBox(height: 2),
              Text(
                insight.message,
                style: AppTypography.smallLabel
                    .copyWith(color: context.appTextSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
