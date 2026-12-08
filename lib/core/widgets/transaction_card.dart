import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../theme/theme_context.dart';
import '../utils/rupiah_formatter.dart';
import 'category_avatar.dart';

/// Kartu satu transaksi untuk daftar riwayat.
class TransactionCard extends StatelessWidget {
  final String title;
  final String note;
  final int amount;
  final DateTime date;
  final bool isIncome;
  final String categoryIcon;
  final Color? categoryColor;
  final VoidCallback? onTap;

  const TransactionCard({
    super.key,
    required this.title,
    this.note = '',
    required this.amount,
    required this.date,
    required this.isIncome,
    required this.categoryIcon,
    this.categoryColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                CategoryAvatar(
                  icon: categoryIcon,
                  colorOverride: categoryColor,
                  size: 40,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.cardTitle.copyWith(fontSize: 15),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        note.isNotEmpty
                            ? '$note · ${_formatTime()}'
                            : _formatTime(),
                        style: AppTypography.smallLabel
                            .copyWith(color: context.appTextSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '${isIncome ? '+' : '-'}${RupiahFormatter.format(amount)}',
                  style: AppTypography.amountDisplay.copyWith(
                    fontSize: 15,
                    color: isIncome
                        ? AppColors.incomeGreen
                        : AppColors.expensePink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime() {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime d = DateTime(date.year, date.month, date.day);
    final int diff = today.difference(d).inDays;

    final String hh = date.hour.toString().padLeft(2, '0');
    final String mm = date.minute.toString().padLeft(2, '0');

    if (diff == 0) return 'Hari ini $hh:$mm';
    if (diff == 1) return 'Kemarin $hh:$mm';
    return '${date.day}/${date.month} $hh:$mm';
  }
}
