/// Konfigurasi backend dari `--dart-define`.
///
/// Kosong berarti aplikasi berjalan mode lokal (tanpa sync).
class BackendConfig {
  const BackendConfig._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// Supabase baru memakai publishable key. Nama lama `SUPABASE_ANON_KEY`
  /// tetap didukung sebagai fallback.
  static const String supabaseKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: String.fromEnvironment('SUPABASE_ANON_KEY'),
  );

  static bool _initialized = false;

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;

  static bool get isAvailable => isConfigured && _initialized;

  static void markInitialized() {
    _initialized = true;
  }
}
