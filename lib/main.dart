import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_auth_ui/supabase_auth_ui.dart';

import 'core/backend/backend_config.dart';
import 'core/localization/auth_ui_localizations.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_provider.dart';
import 'features/startup/startup_gate.dart';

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
      locale: const Locale('id'),
      supportedLocales: const <Locale>[Locale('id'), Locale('en')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        IdAuthLocalizationsDelegate(),
        ...SupabaseAuthUILocalizations.localizationsDelegates,
      ],
      home: const StartupGate(),
    );
  }
}
