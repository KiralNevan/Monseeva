import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/summary_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_context.dart';
import '../../core/utils/rupiah_formatter.dart';
import '../../core/widgets/category_avatar.dart';
import '../../data/models.dart';

/// Menampilkan modal untuk set/ubah budget satu kategori pada bulan terpilih.
///
/// Dipakai dari layar Budget. `category` = kategori yang diatur.
Future<void> showSetBudgetSheet(
  BuildContext context,
  WidgetRef ref,
  Category category,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext ctx) => _SetBudgetSheet(category: category),
  );
}

class _SetBudgetSheet extends ConsumerStatefulWidget {
  final Category category;

  const _SetBudgetSheet({required this.category});

  @override
  ConsumerState<_SetBudgetSheet> createState() => _SetBudgetSheetState();
}

class _SetBudgetSheetState extends ConsumerState<_SetBudgetSheet> {
  String _amountText = '';
  bool _saving = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  /// Isi nominal dari budget yang sudah ada (kalau ada).
  Future<void> _loadExisting() async {
    final MonthKey key = ref.read(selectedMonthProvider);
    final row = await ref
        .read(budgetRepositoryProvider)
        .findByCategory(widget.category.id, key.year, key.month);
    if (!mounted) return;
    setState(() {
      _amountText = row == null ? '' : row.amount.toString();
      _loading = false;
    });
  }

  int get _amount => int.tryParse(_amountText) ?? 0;

  void _appendDigit(String d) {
    setState(() {
      if (_amountText.length >= 15) return;
      if (_amountText == '0') _amountText = '';
      _amountText += d;
    });
  }

  void _backspace() {
    setState(() {
      if (_amountText.isNotEmpty) {
        _amountText = _amountText.substring(0, _amountText.length - 1);
      }
    });
  }

  void _addPreset(int value) {
    setState(() {
      _amountText = (_amount + value).toString();
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final MonthKey key = ref.read(selectedMonthProvider);
    await ref.read(budgetRepositoryProvider).setBudget(
          categoryId: widget.category.id,
          amount: _amount,
          year: key.year,
          month: key.month,
        );
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _amount <= 0
              ? 'Budget ${widget.category.name} dihapus'
              : 'Budget ${widget.category.name} tersimpan! 💰',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color color = _hexToColor(widget.category.color);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: context.appSurface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(28),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: context.appBorder,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            Row(
              children: [
                CategoryAvatar(
                  icon: widget.category.icon,
                  colorOverride: color,
                  size: 40,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Budget ${widget.category.name}',
                        style: AppTypography.cardTitle,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Limit pengeluaran bulan ini',
                        style: AppTypography.smallLabel
                            .copyWith(color: context.appTextSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: CircularProgressIndicator(),
              )
            else ...<Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Limit bulanan',
                  style: AppTypography.smallLabel
                      .copyWith(color: context.appTextSecondary),
                ),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _amount == 0 ? 'Rp 0' : RupiahFormatter.format(_amount),
                  style: AppTypography.heroNumber.copyWith(fontSize: 32),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final int preset in <int>[
                    100000,
                    250000,
                    500000,
                    1000000,
                  ])
                    ActionChip(
                      label: Text('+${RupiahFormatter.format(preset)}'),
                      onPressed: () => _addPreset(preset),
                      backgroundColor: context.appPrimaryLight,
                      labelStyle: AppTypography.smallLabel
                          .copyWith(color: AppColors.primary),
                      side: BorderSide.none,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.base),
              _keypad(),
              const SizedBox(height: AppSpacing.base),
              Row(
                children: [
                  if (_amountText.isNotEmpty)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _saving
                            ? null
                            : () => setState(() => _amountText = ''),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(color: context.appBorder),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.buttonRadius,
                            ),
                          ),
                        ),
                        child: const Text(
                          'Hapus',
                          style: TextStyle(color: AppColors.dangerRed),
                        ),
                      ),
                    ),
                  if (_amountText.isNotEmpty)
                    const SizedBox(width: AppSpacing.md),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Simpan'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _keypad() {
    const List<List<String>> rows = <List<String>>[
      <String>['1', '2', '3'],
      <String>['4', '5', '6'],
      <String>['7', '8', '9'],
      <String>['000', '0', '<'],
    ];

    return Column(
      children: rows.map((List<String> row) {
        return Row(
          children: row.map((String key) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Material(
                  color: context.appBackground,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      if (key == '<') {
                        _backspace();
                      } else if (key == '000') {
                        _appendDigit('0');
                        _appendDigit('0');
                        _appendDigit('0');
                      } else {
                        _appendDigit(key);
                      }
                    },
                    child: SizedBox(
                      height: 48,
                      child: Center(
                        child: key == '<'
                            ? const Icon(Icons.backspace_outlined, size: 20)
                            : Text(
                                key,
                                style: AppTypography.cardTitle
                                    .copyWith(fontSize: 18),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      }).toList(),
    );
  }

  Color _hexToColor(String hex) {
    final String cleaned = hex.replaceAll('#', '');
    return Color(int.parse('FF$cleaned', radix: 16));
  }
}
