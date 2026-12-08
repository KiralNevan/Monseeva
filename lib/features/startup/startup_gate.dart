import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/backend/auth_service.dart';
import '../../core/backend/backend_config.dart';
import '../../core/backend/sync_service.dart';
import '../../core/providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_context.dart';
import '../../data/repositories/settings_repository.dart';
import '../auth/auth_gate_screen.dart';
import '../auth/backend_unavailable_screen.dart';
import '../auth/sync_mismatch_screen.dart';
import '../home/app_home_shell.dart';
import '../onboarding/onboarding_screen.dart';

/// Penentu layar awal: onboarding → login wajib → beranda.
class StartupGate extends ConsumerStatefulWidget {
  const StartupGate({super.key});

  @override
  ConsumerState<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends ConsumerState<StartupGate> {
  bool _localMode = false;
  AppUser? _mismatchUser;
  String? _lastSyncedUserId;

  bool get _canUseLocalMode => kDebugMode && BackendConfig.allowLocalMode;

  Future<void> _syncFor(AppUser user) async {
    final SyncService? sync = ref.read(syncServiceProvider);
    if (sync == null) return;
    try {
      await sync.sync(userId: user.id);
    } on SyncAccountMismatch {
      if (mounted) setState(() => _mismatchUser = user);
    } catch (_) {
      // Sync gagal tidak boleh menghalangi pemakaian lokal.
    }
  }

  Future<void> _resetLocalForMismatch() async {
    final AppUser? user = _mismatchUser;
    if (user == null) return;
    final SettingsRepository settings = ref.read(settingsRepositoryProvider);
    await settings.clearAllLocalData();
    await settings.set(SettingsRepository.keyOnboarded, 'true');
    await ref.read(categoryRepositoryProvider).seedDefaultsIfEmpty();
    if (!mounted) return;
    setState(() {
      _mismatchUser = null;
      _lastSyncedUserId = null;
    });
    await _syncFor(user);
  }

  Future<void> _signOutMismatch() async {
    await ref.read(authServiceProvider).signOut();
    if (!mounted) return;
    setState(() {
      _mismatchUser = null;
      _lastSyncedUserId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<bool> onboarded = ref.watch(onboardedProvider);
    final AsyncValue<AppUser?> auth = ref.watch(authStateProvider);
    final bool backendAvailable = ref.watch(backendAvailableProvider);

    ref.listen<AsyncValue<AppUser?>>(authStateProvider, (
      AsyncValue<AppUser?>? previous,
      AsyncValue<AppUser?> next,
    ) {
      final AppUser? user = next.valueOrNull;
      if (user == null) {
        _lastSyncedUserId = null;
        return;
      }
      if (_lastSyncedUserId == user.id) return;
      _lastSyncedUserId = user.id;
      _syncFor(user);
    });

    return onboarded.when(
      loading: () => const _Splash(),
      error: (Object error, StackTrace stack) => const OnboardingScreen(),
      data: (bool done) {
        if (!done) return const OnboardingScreen();

        if (_mismatchUser != null) {
          return SyncMismatchScreen(
            user: _mismatchUser!,
            onResetLocal: _resetLocalForMismatch,
            onSignOut: _signOutMismatch,
          );
        }

        if (!backendAvailable) {
          if (_localMode) return const AppHomeShell();
          return BackendUnavailableScreen(
            onContinueLocal: _canUseLocalMode
                ? () => setState(() => _localMode = true)
                : null,
          );
        }

        return auth.when(
          loading: () => const _Splash(),
          error: (Object error, StackTrace stack) => _ErrorScreen(
            message: '$error',
            onRetry: () => ref.invalidate(authStateProvider),
          ),
          data: (AppUser? user) =>
              user == null ? const AuthGateScreen() : const AppHomeShell(),
        );
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appBackground,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.asset(
                'assets/monseeva_logo.png',
                width: 72,
                height: 72,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

class _ErrorScreen extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorScreen({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appBackground,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.x2xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: AppSpacing.md),
              const Text('Gagal memuat akun', style: AppTypography.cardTitle),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                style: AppTypography.body.copyWith(
                  color: context.appTextSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.base),
              ElevatedButton(
                onPressed: onRetry,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
