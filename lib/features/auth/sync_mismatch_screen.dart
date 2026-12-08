import 'package:flutter/material.dart';

import '../../core/backend/auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_context.dart';

/// Muncul kalau data lokal terikat ke akun sync yang berbeda.
class SyncMismatchScreen extends StatefulWidget {
  final AppUser user;
  final Future<void> Function() onResetLocal;
  final Future<void> Function() onSignOut;

  const SyncMismatchScreen({
    super.key,
    required this.user,
    required this.onResetLocal,
    required this.onSignOut,
  });

  @override
  State<SyncMismatchScreen> createState() => _SyncMismatchScreenState();
}

class _SyncMismatchScreenState extends State<SyncMismatchScreen> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.x2xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 64,
                    color: AppColors.warningOrange,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text(
                    'Data lokal milik akun lain',
                    style: AppTypography.pageTitle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Perangkat ini sudah pernah dipakai untuk sync akun lain. '
                    'Data lokal tidak boleh dicampur ke ${widget.user.email}.',
                    style: AppTypography.body.copyWith(
                      color: context.appTextSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _busy ? null : () => _run(widget.onResetLocal),
                      child: const Text('Hapus data lokal & pakai akun ini'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton(
                    onPressed: _busy ? null : () => _run(widget.onSignOut),
                    child: const Text('Keluar'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Pastikan kamu sudah punya backup sebelum menghapus data '
                    'lokal.',
                    style: AppTypography.smallLabel.copyWith(
                      color: context.appTextSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
