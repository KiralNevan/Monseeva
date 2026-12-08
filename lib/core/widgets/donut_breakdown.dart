import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';

/// Data satu segmen donut.
class DonutSlice {
  final String name;
  final int amount;
  final Color color;

  const DonutSlice({
    required this.name,
    required this.amount,
    required this.color,
  });
}

/// Donut chart komposisi pengeluaran per kategori.
class DonutBreakdown extends StatelessWidget {
  final List<DonutSlice> data;
  final String title;

  const DonutBreakdown({
    super.key,
    required this.data,
    this.title = 'Komposisi Pengeluaran',
  });

  @override
  Widget build(BuildContext context) {
    final int total =
        data.fold<int>(0, (int sum, DonutSlice s) => sum + s.amount);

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
          Text(title, style: AppTypography.cardTitle),
          const SizedBox(height: AppSpacing.lg),
          if (data.isEmpty || total == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: context.appPrimaryLight,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.celebration_outlined,
                        color: AppColors.primary,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Belum ada pengeluaran bulan ini',
                      style: AppTypography.body
                          .copyWith(color: context.appTextSecondary),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Yuk mulai catat pengeluaranmu',
                      style: AppTypography.smallLabel
                          .copyWith(color: context.appTextSecondary),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 140,
                  height: 140,
                  child: _buildDonut(),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    children: data
                        .map(
                          (DonutSlice s) => _LegendItem(
                            slice: s,
                            total: total,
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildDonut() {
    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 42,
        startDegreeOffset: -90,
        borderData: FlBorderData(show: false),
        sections: data.map((DonutSlice s) {
          return PieChartSectionData(
            value: s.amount.toDouble(),
            color: s.color,
            radius: 22,
            showTitle: false,
          );
        }).toList(),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final DonutSlice slice;
  final int total;

  const _LegendItem({required this.slice, required this.total});

  @override
  Widget build(BuildContext context) {
    final double pct = total > 0 ? slice.amount / total * 100 : 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: slice.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              slice.name,
              style: AppTypography.body.copyWith(fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '${pct.toStringAsFixed(0)}%',
            style: AppTypography.smallLabel
                .copyWith(color: context.appTextSecondary),
          ),
        ],
      ),
    );
  }
}
