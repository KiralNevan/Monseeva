import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_auth_ui/supabase_auth_ui.dart';

import '../../core/backend/backend_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_context.dart';

/// Layar wajib login setelah onboarding.
class AuthGateScreen extends StatefulWidget {
  const AuthGateScreen({super.key});

  @override
  State<AuthGateScreen> createState() => _AuthGateScreenState();
}

class _AuthGateScreenState extends State<AuthGateScreen> {
  bool _checkEmail = false;
  String? _error;

  bool get _showGoogle {
    if (!BackendConfig.googleAuthEnabled) return false;
    if (kIsWeb) return true;
    return Platform.isAndroid || Platform.isIOS || Platform.isMacOS;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appBackground,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.x2xl,
                AppSpacing.lg,
                AppSpacing.x2xl,
              ),
              children: [
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.asset(
                      'assets/monseeva_logo.png',
                      width: 76,
                      height: 76,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  'Masuk ke Monseeva',
                  style: AppTypography.pageTitle,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Akun dipakai untuk menyimpan dan mencadangkan data '
                  'keuanganmu, serta sync antar perangkat.',
                  style: AppTypography.body.copyWith(
                    color: context.appTextSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                if (_checkEmail)
                  _checkEmailCard(context)
                else ...[
                  if (_showGoogle) ...[
                    SupaSocialsAuth(
                      socialProviders: const <OAuthProvider>[
                        OAuthProvider.google,
                      ],
                      redirectUrl: BackendConfig.authRedirectUrl,
                      colored: true,
                      showSuccessSnackBar: false,
                      oAuthButtonLabels: <OAuthProvider, String>{
                        OAuthProvider.google: 'Lanjut dengan Google',
                      },
                      onSuccess: (Session session) {},
                      onError: (Object error) {
                        if (!mounted) return;
                        setState(() => _error = error.toString());
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(child: Divider(color: context.appBorder)),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                          ),
                          child: Text(
                            'atau',
                            style: AppTypography.smallLabel.copyWith(
                              color: context.appTextSecondary,
                            ),
                          ),
                        ),
                        Expanded(child: Divider(color: context.appBorder)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  SupaEmailAuth(
                    autofocus: false,
                    redirectTo: BackendConfig.authRedirectUrl,
                    resetPasswordRedirectTo: BackendConfig.authRedirectUrl,
                    showConfirmPasswordField: true,
                    enableAutomaticFormSubmission: false,
                    metadataFields: <MetaDataField>[
                      MetaDataField(
                        prefixIcon: const Icon(Icons.person_outline),
                        label: 'Nama panggilan',
                        key: 'full_name',
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama panggilan wajib diisi';
                          }
                          if (value.trim().length > 30) {
                            return 'Nama maksimal 30 karakter';
                          }
                          return null;
                        },
                      ),
                    ],
                    onSignInComplete: (AuthResponse response) {},
                    onSignUpComplete: (AuthResponse response) {
                      if (response.session == null && mounted) {
                        setState(() => _checkEmail = true);
                      }
                    },
                    onError: (Object error) {
                      if (!mounted) return;
                      setState(() => _error = error.toString());
                    },
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    _error!,
                    style: AppTypography.smallLabel.copyWith(
                      color: AppColors.dangerRed,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Data keuangan disimpan di server sync Monseeva (Supabase). '
                  'Kamu bisa menghapus akun kapan saja dari Pengaturan.',
                  style: AppTypography.smallLabel.copyWith(
                    color: context.appTextSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: () => _showPrivacy(context),
                  child: const Text('Kebijakan Privasi'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _checkEmailCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Column(
        children: [
          const Icon(Icons.mark_email_read_outlined, size: 42),
          const SizedBox(height: AppSpacing.md),
          const Text('Cek email kamu', style: AppTypography.cardTitle),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Kami sudah mengirim link konfirmasi. Setelah diklik, masuk '
            'kembali dengan email dan password yang sama.',
            style: AppTypography.body.copyWith(
              color: context.appTextSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.base),
          TextButton(
            onPressed: () => setState(() => _checkEmail = false),
            child: const Text('Kembali ke masuk'),
          ),
        ],
      ),
    );
  }

  void _showPrivacy(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Privasi & data'),
        content: const Text(
          'Data transaksi, kategori, budget, dan target disimpan di server '
          'sync (Supabase) agar bisa dipulihkan dan dipakai antar perangkat. '
          'Setiap akun hanya bisa mengakses datanya sendiri. Kamu bisa '
          'mengekspor atau menghapus seluruh data dari Pengaturan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }
}
