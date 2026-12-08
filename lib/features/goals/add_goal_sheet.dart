import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_context.dart';
import '../../data/models.dart';

/// Menampilkan modal untuk membuat / mengubah goal.
///
/// Kalau [existing] null => mode "buat baru". Kalau ada => mode "ubah".
Future<void> showAddGoalSheet(
  BuildContext context,
  WidgetRef ref, {
  Goal? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext ctx) => _AddGoalSheet(existing: existing),
  );
}

class _AddGoalSheet extends ConsumerStatefulWidget {
  final Goal? existing;

  const _AddGoalSheet({this.existing});

  @override
  ConsumerState<_AddGoalSheet> createState() => _AddGoalSheetState();
}

class _AddGoalSheetState extends ConsumerState<_AddGoalSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _targetCtrl;
  late final TextEditingController _savedCtrl;
  DateTime? _deadline;
  bool _saving = false;
  String? _error;

  /// Emoji pilihan untuk ikon goal.
  static const List<String> _icons = <String>[
    '🎯',
    '💻',
    '📱',
    '🎧',
    '📚',
    '✈️',
    '🏠',
    '🛵',
    '👟',
    '🎮',
    '🎸',
    '💰',
  ];
  String _icon = '🎯';

  @override
  void initState() {
    super.initState();
    final Goal? g = widget.existing;
    _nameCtrl = TextEditingController(text: g?.name ?? '');
    _targetCtrl = TextEditingController(
      text: g == null ? '' : g.targetAmount.toString(),
    );
    _savedCtrl = TextEditingController(
      text: g == null ? '' : g.savedAmount.toString(),
    );
    _deadline = g?.deadline;
    _icon = g?.icon ?? '🎯';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _targetCtrl.dispose();
    _savedCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now.add(const Duration(days: 30)),
      firstDate: now,
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  Future<void> _save() async {
    final String name = _nameCtrl.text.trim();
    final int target = int.tryParse(_targetCtrl.text.trim()) ?? 0;
    final int saved = int.tryParse(_savedCtrl.text.trim()) ?? 0;

    if (name.isEmpty) {
      setState(() => _error = 'Nama target wajib diisi');
      return;
    }
    if (target <= 0) {
      setState(() => _error = 'Nominal target harus lebih dari 0');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final repo = ref.read(goalRepositoryProvider);
    if (widget.existing == null) {
      await repo.create(
        name: name,
        targetAmount: target,
        savedAmount: saved,
        deadline: _deadline,
        icon: _icon,
      );
    } else {
      await repo.update(
        widget.existing!.id,
        name: name,
        targetAmount: target,
        savedAmount: saved,
        deadline: _deadline,
        clearDeadline: _deadline == null,
        icon: _icon,
      );
    }

    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.existing == null
              ? 'Target "$name" dibuat! 🎯'
              : 'Target "$name" diperbarui!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.appBorder,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.base),
              Text(
                widget.existing == null ? 'Target Baru' : 'Ubah Target',
                style: AppTypography.cardTitle,
              ),
              const SizedBox(height: AppSpacing.base),
              TextField(
                controller: _nameCtrl,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nama target',
                  hintText: 'cth. Beli laptop',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _targetCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nominal target (Rp)',
                  hintText: 'cth. 8000000',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _savedCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Sudah terkumpul (Rp)',
                  hintText: 'Opsional, default 0',
                ),
              ),
              const SizedBox(height: AppSpacing.base),
              Text(
                'Ikon',
                style: AppTypography.smallLabel
                    .copyWith(color: context.appTextSecondary),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final String emoji in _icons)
                    GestureDetector(
                      onTap: () => setState(() => _icon = emoji),
                      child: Container(
                        width: 42,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _icon == emoji
                              ? context.appPrimaryLight
                              : context.appBackground,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _icon == emoji
                                ? AppColors.primary
                                : context.appBorder,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 20),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.base),
              InkWell(
                onTap: _pickDeadline,
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.base),
                  decoration: BoxDecoration(
                    color: context.appBackground,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: context.appBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: context.appTextSecondary,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          _deadline == null
                              ? 'Tambah tenggat (opsional)'
                              : 'Tenggat: ${_formatDate(_deadline!)}',
                          style: AppTypography.body.copyWith(
                            color: _deadline == null
                                ? context.appTextSecondary
                                : context.appTextPrimary,
                          ),
                        ),
                      ),
                      if (_deadline != null)
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => setState(() => _deadline = null),
                        ),
                    ],
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  _error!,
                  style: AppTypography.smallLabel
                      .copyWith(color: AppColors.dangerRed),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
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
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
}
