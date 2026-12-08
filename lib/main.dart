import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/backend/auth_service.dart';
import 'core/backend/backend_config.dart';
import 'core/backend/sync_service.dart';
import 'core/providers.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_provider.dart';
import 'features/onboarding/onboarding_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  if (BackendConfig.isConfigured) {
    try {
      await Supabase.initialize(
        url: BackendConfig.supabaseUrl,
        publishableKey: BackendConfig.supabaseKey,
      );
      BackendConfig.markInitialized();
    } catch (_) {
      // Aplikasi tetap bisa dipakai offline tanpa backend.
    }
  }
  runApp(
    const ProviderScope(child: MonseevaApp()),
  );
}

class MonseevaApp extends ConsumerStatefulWidget {
  const MonseevaApp({super.key});

  @override
  ConsumerState<MonseevaApp> createState() => _MonseevaAppState();
}

class _MonseevaAppState extends ConsumerState<MonseevaApp> {
  @override
  void initState() {
    super.initState();
    _loadTheme();
    _syncOnStartup();
  }

  /// Sync diam-diam saat app dibuka kalau user sudah login.
  Future<void> _syncOnStartup() async {
    final SyncService? sync = ref.read(syncServiceProvider);
    final AppUser? user = ref.read(authServiceProvider).currentUser;
    if (sync == null || user == null) return;
    try {
      await sync.sync(userId: user.id);
    } catch (_) {
      // Sync gagal saat startup tidak boleh menghalangi pemakaian offline.
    }
  }

  /// Muat tema tersimpan dari database setelah frame pertama.
  Future<void> _loadTheme() async {
    try {
      final ThemeMode mode = await readStoredThemeMode(ref);
      if (!mounted) return;
      ref.read(themeModeProvider.notifier).state = mode;
    } catch (_) {
      // Abaikan - tetap pakai tema default.
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeMode mode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: 'Monseeva',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: mode,
      home: const OnboardingGate(),
    );
  }
}
