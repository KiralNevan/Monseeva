import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_context.dart';
import '../../core/utils/rupiah_formatter.dart';
import '../../data/models.dart';

/// Menampilkan bottom sheet input/ubah transaksi.
Future<void> showTransactionInputSheet(
  BuildContext context,
  WidgetRef ref, {
  Transaction? editing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext ctx) => _InputSheet(editing: editing),
  );
}

class _InputSheet extends ConsumerStatefulWidget {
  final Transaction? editing;

  const _InputSheet({this.editing});

  @override
  ConsumerState<_InputSheet> createState() => _InputSheetState();
}

class _InputSheetState extends ConsumerState<_InputSheet> {
  String _type = 'expense';
  String _amountText = '';
  String? _categoryId;
  final TextEditingController _noteController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final Transaction? e = widget.editing;
    if (e != null) {
      _type = e.type;
      _amountText = e.amount.toString();
      _categoryId = e.categoryId;
      _noteController.text = e.note;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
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
      final int current = _amount;
      _amountText = (current + value).toString();
    });
  }

  Future<void> _save() async {
    if (_amount <= 0 || _categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi nominal dan pilih kategori dulu ya')),
      );
      return;
    }
    setState(() => _saving = true);

    final repo = ref.read(transactionRepositoryProvider);
    if (widget.editing != null) {
      await repo.update(
        id: widget.editing!.id,
        type: _type,
        amount: _amount,
        categoryId: _categoryId!,
        date: widget.editing!.date,
        note: _noteController.text.trim(),
      );
    } else {
      await repo.create(
        type: _type,
        amount: _amount,
        categoryId: _categoryId!,
        date: DateTime.now(),
        note: _noteController.text.trim(),
      );
    }

    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tersimpan! 💰')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Category>> catAsync = ref.watch(categoriesProvider);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.6,
        maxChildSize: 0.95,
        expand: false,
        builder: (BuildContext context, ScrollController scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: context.appSurface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.md),
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.appBorder,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: AppSpacing.base),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: _typeToggle(),
                ),
                const SizedBox(height: AppSpacing.lg),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: _amountDisplay(),
                ),
                const SizedBox(height: AppSpacing.base),
                Expanded(
                  child: catAsync.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    error: (Object e, _) => Center(child: Text('Error: $e')),
                    data: (List<Category> cats) => _body(cats),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _typeToggle() {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.appPrimaryLight,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          _typeButton('Pengeluaran', 'expense'),
          _typeButton('Pemasukan', 'income'),
        ],
      ),
    );
  }

  Widget _typeButton(String label, String value) {
    final bool active = _type == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _type = value;
          _categoryId = null;
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: AppTypography.smallLabel.copyWith(
              color: active ? Colors.white : context.appTextSecondary,
              fontWeight: active ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _amountDisplay() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nominal',
          style: AppTypography.smallLabel
              .copyWith(color: context.appTextSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          _amount == 0 ? 'Rp 0' : RupiahFormatter.format(_amount),
          style: AppTypography.heroNumber.copyWith(fontSize: 34),
        ),
        const Divider(height: AppSpacing.lg),
        TextField(
          controller: _noteController,
          decoration: const InputDecoration(
            hintText: 'Catatan (opsional)',
            isDense: true,
          ),
        ),
      ],
    );
  }

  Widget _body(List<Category> cats) {
    final List<Category> filtered =
        cats.where((Category c) => c.type == _type).toList();

    return ListView(
      controller: null,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      children: [
        Text('Kategori', style: AppTypography.cardTitle.copyWith(fontSize: 14)),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: filtered.map((Category c) {
            final bool selected = c.id == _categoryId;
            return _categoryChip(c, selected);
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Nominal Cepat',
          style: AppTypography.cardTitle.copyWith(fontSize: 14),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            for (final int preset in <int>[5000, 10000, 20000, 50000])
              ActionChip(
                label: Text('+${RupiahFormatter.format(preset)}'),
                onPressed: () => _addPreset(preset),
                backgroundColor: context.appPrimaryLight,
                labelStyle:
                    AppTypography.smallLabel.copyWith(color: AppColors.primary),
                side: BorderSide.none,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _keypad(),
        const SizedBox(height: AppSpacing.base),
        SizedBox(
          width: double.infinity,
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
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }

  Widget _categoryChip(Category c, bool selected) {
    final Color color =
        Color(int.parse('FF${c.color.replaceAll('#', '')}', radix: 16));
    return GestureDetector(
      onTap: () => setState(() => _categoryId = c.id),
      child: Container(
        width: 76,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color:
              selected ? color.withValues(alpha: 0.15) : context.appBackground,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(
            color: selected ? color : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Text(c.icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            Text(
              c.name,
              style: AppTypography.smallLabel.copyWith(fontSize: 10),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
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
                child: _keypadButton(key),
              ),
            );
          }).toList(),
        );
      }).toList(),
    );
  }

  Widget _keypadButton(String key) {
    return Material(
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
          height: 52,
          child: Center(
            child: key == '<'
                ? const Icon(Icons.backspace_outlined, size: 20)
                : Text(
                    key,
                    style: AppTypography.cardTitle.copyWith(fontSize: 18),
                  ),
          ),
        ),
      ),
    );
  }
}
