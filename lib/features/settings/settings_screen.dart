import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_mode_provider.dart';
import '../../core/utils/backup_file_service.dart';
import '../../core/utils/csv_exporter.dart';
import '../../data/models.dart';
import '../../data/repositories/settings_repository.dart';
import '../account/account_screen.dart';

/// Layar pengaturan aplikasi: tema, ekspor data, hapus data, tentang.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _exportingCsv = false;
  bool _exportingBackup = false;
  bool _restoringBackup = false;

  bool get _busy => _exportingCsv || _exportingBackup || _restoringBackup;

  Future<void> _setThemeMode(ThemeMode mode) async {
    ref.read(themeModeProvider.notifier).state = mode;
    await ref
        .read(settingsRepositoryProvider)
        .set(SettingsRepository.keyThemeMode, themeModeToString(mode));
  }

  Future<void> _exportCsv() async {
    setState(() => _exportingCsv = true);
    try {
      final List<Transaction> tx =
          ref.read(allTransactionsProvider).valueOrNull ?? <Transaction>[];
      if (tx.isEmpty) {
        _snack('Belum ada transaksi untuk diekspor');
        return;
      }
      final List<Category> cats =
          ref.read(allCategoriesProvider).valueOrNull ?? <Category>[];
      final Map<String, String> nameById = <String, String>{
        for (final Category c in cats) c.id: c.name,
      };

      final String csv = CsvExporter.build(tx, nameById);
      final File file = await CsvExporter.saveToTemp(
        csv,
        filename: 'monseeva_transaksi_${_timestamp()}.csv',
      );
      await BackupFileService.shareFile(
        file,
        subject: 'Monseeva — Ekspor CSV',
        text: 'Ekspor transaksi Monseeva',
      );
      _snack('CSV siap dibagikan');
    } catch (e) {
      _snack('Gagal mengekspor: $e');
    } finally {
      if (mounted) setState(() => _exportingCsv = false);
    }
  }

  Future<void> _exportBackup() async {
    setState(() => _exportingBackup = true);
    try {
      final Map<String, dynamic> data =
          await ref.read(backupRepositoryProvider).exportData();
      final String json = const JsonEncoder.withIndent('  ').convert(data);
      final File file = await BackupFileService.writeTemp(
        json,
        'monseeva_backup_${_timestamp()}.json',
      );
      await BackupFileService.shareFile(
        file,
        subject: 'Monseeva — Backup data',
        text: 'File backup data Monseeva',
      );
      _snack('Backup siap dibagikan');
    } catch (e) {
      _snack('Gagal membuat backup: $e');
    } finally {
      if (mounted) setState(() => _exportingBackup = false);
    }
  }

  Future<void> _restoreBackup() async {
    setState(() => _restoringBackup = true);
    try {
      final String? text = await BackupFileService.pickJsonText();
      if (text == null) return;

      final Object? decoded = jsonDecode(text);
      if (decoded is! Map) {
        throw const FormatException('Isi file bukan backup yang valid');
      }
      final Map<String, dynamic> data = Map<String, dynamic>.from(decoded);

      if (!mounted) return;
      final bool? ok = await _confirmRestore();
      if (ok != true) return;

      await ref.read(backupRepositoryProvider).importData(data);
      final ThemeMode mode = await readStoredThemeMode(ref);
      ref.read(themeModeProvider.notifier).state = mode;
      ref.invalidate(allTransactionsProvider);
      ref.invalidate(categoriesProvider);
      ref.invalidate(allCategoriesProvider);
      ref.invalidate(allBudgetsProvider);
      ref.invalidate(allGoalsProvider);
      _snack('Data berhasil dipulihkan');
    } on FormatException catch (e) {
      _snack(e.message);
    } catch (e) {
      _snack('Gagal memulihkan: $e');
    } finally {
      if (mounted) setState(() => _restoringBackup = false);
    }
  }

  Future<bool?> _confirmRestore() {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Pulihkan data?'),
        content: const Text(
          'Semua transaksi, budget, target, dan kategori saat ini akan '
          'diganti dengan isi file backup. Tindakan ini tidak bisa dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Pulihkan'),
          ),
        ],
      ),
    );
  }

  String _timestamp() {
    final DateTime n = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${n.year}${two(n.month)}${two(n.day)}_'
        '${two(n.hour)}${two(n.minute)}';
  }

  Future<void> _confirmClearData() async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Hapus semua data?'),
        content: const Text(
          'Semua transaksi, budget, dan target akan dihapus. Tindakan ini '
          'tidak bisa dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppColors.dangerRed),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;

    await ref.read(settingsRepositoryProvider).clearAllData();
    if (!mounted) return;
    _snack('Semua data telah dihapus');
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeMode mode = ref.watch(themeModeProvider);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bg = isDark ? AppColors.darkBackground : AppColors.background;
    final Color surface = isDark ? AppColors.darkSurface : AppColors.surface;
    final Color textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final Color textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        title: const Text('Pengaturan'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.x2xl,
        ),
        children: [
          _sectionTitle('Akun', textSecondary),
          _card(
            surface,
            children: [
              ListTile(
                leading: const Icon(Icons.cloud_outlined),
                title: Text(
                  'Akun & Sinkronisasi',
                  style: TextStyle(color: textPrimary),
                ),
                subtitle: Text(
                  'Opsional — sinkronkan data antar HP',
                  style: TextStyle(color: textSecondary),
                ),
                onTap: _busy
                    ? null
                    : () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const AccountScreen(),
                          ),
                        ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _sectionTitle('Tampilan', textSecondary),
          _card(
            surface,
            children: [
              RadioGroup<ThemeMode>(
                groupValue: mode,
                onChanged: (ThemeMode? m) =>
                    m == null ? null : _setThemeMode(m),
                child: Column(
                  children: [
                    RadioListTile<ThemeMode>(
                      value: ThemeMode.light,
                      title: Text(
                        'Terang',
                        style: TextStyle(color: textPrimary),
                      ),
                      activeColor: AppColors.primary,
                    ),
                    RadioListTile<ThemeMode>(
                      value: ThemeMode.dark,
                      title: Text(
                        'Gelap',
                        style: TextStyle(color: textPrimary),
                      ),
                      activeColor: AppColors.primary,
                    ),
                    RadioListTile<ThemeMode>(
                      value: ThemeMode.system,
                      title: Text(
                        'Ikuti sistem',
                        style: TextStyle(color: textPrimary),
                      ),
                      activeColor: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _sectionTitle('Data', textSecondary),
          _card(
            surface,
            children: [
              ListTile(
                leading: _exportingCsv
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.file_download_outlined),
                title: Text(
                  'Ekspor CSV',
                  style: TextStyle(color: textPrimary),
                ),
                subtitle: Text(
                  'Bagikan transaksi sebagai berkas .csv',
                  style: TextStyle(color: textSecondary),
                ),
                onTap: _busy ? null : _exportCsv,
              ),
              const Divider(height: 1),
              ListTile(
                leading: _exportingBackup
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.backup_outlined),
                title: Text(
                  'Backup data',
                  style: TextStyle(color: textPrimary),
                ),
                subtitle: Text(
                  'Simpan transaksi, budget, target, dan pengaturan',
                  style: TextStyle(color: textSecondary),
                ),
                onTap: _busy ? null : _exportBackup,
              ),
              const Divider(height: 1),
              ListTile(
                leading: _restoringBackup
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.restore_outlined),
                title: Text(
                  'Pulihkan data',
                  style: TextStyle(color: textPrimary),
                ),
                subtitle: Text(
                  'Ganti data saat ini dengan isi file backup',
                  style: TextStyle(color: textSecondary),
                ),
                onTap: _busy ? null : _restoreBackup,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  color: AppColors.dangerRed,
                ),
                title: const Text(
                  'Hapus semua data',
                  style: TextStyle(color: AppColors.dangerRed),
                ),
                subtitle: Text(
                  'Menghapus transaksi, budget, dan target',
                  style: TextStyle(color: textSecondary),
                ),
                onTap: _busy ? null : _confirmClearData,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _sectionTitle('Tentang', textSecondary),
          _card(
            surface,
            children: [
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(
                  'Monseeva',
                  style: TextStyle(color: textPrimary),
                ),
                subtitle: Text(
                  'Versi 1.4.0 • Catatan keuangan mahasiswa',
                  style: TextStyle(color: textSecondary),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(
                  'Privasi',
                  style: TextStyle(color: textPrimary),
                ),
                subtitle: Text(
                  'Semua data tersimpan offline di perangkatmu. Tanpa login, '
                  'tanpa server.',
                  style: TextStyle(color: textSecondary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(
        left: 4,
        bottom: AppSpacing.sm,
      ),
      child: Text(
        text,
        style: AppTypography.smallLabel.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _card(Color color, {required List<Widget> children}) {
    return Container(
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
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      ),
    );
  }
}
