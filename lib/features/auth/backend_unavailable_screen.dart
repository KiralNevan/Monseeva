import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/backend/backend_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_context.dart';

/// Layar yang muncul kalau build tidak punya konfigurasi Supabase.
class BackendUnavailableScreen extends StatelessWidget {
  final VoidCallback? onContinueLocal;

  const BackendUnavailableScreen({super.key, this.onContinueLocal});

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
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.cloud_off_outlined,
                    size: 64,
                    color: AppColors.warningOrange,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text(
                    'Backend belum aktif',
                    style: AppTypography.pageTitle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Build ini belum punya SUPABASE_URL dan '
                    'SUPABASE_PUBLISHABLE_KEY. Login wajib untuk menyimpan '
                    'data, jadi aplikasi belum bisa dibuka.',
                    style: AppTypography.body.copyWith(
                      color: context.appTextSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Jalankan ulang dengan:',
                    style: AppTypography.smallLabel.copyWith(
                      color: context.appTextSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: context.appSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: context.appBorder),
                    ),
                    child: Text(
                      'flutter run -d windows '
                      '--dart-define=SUPABASE_URL=... '
                      '--dart-define=SUPABASE_PUBLISHABLE_KEY=...',
                      style: AppTypography.smallLabel.copyWith(
                        color: context.appTextSecondary,
                      ),
                    ),
                  ),
                  if (kDebugMode && BackendConfig.allowLocalMode) ...[
                    const SizedBox(height: AppSpacing.lg),
                    OutlinedButton(
                      onPressed: onContinueLocal,
                      child: const Text('Lanjut mode lokal (debug)'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
