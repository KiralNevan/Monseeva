import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/settings_repository.dart';
import '../providers.dart';

/// StateProvider untuk ThemeMode aplikasi.
///
/// Nilai awal dibaca dari database (tabel AppSettings) secara asinkron saat
/// startup lewat [readStoredThemeMode]; perubahan langsung disimpan kembali.
/// Di web preview provider ini di-override jadi nilai default (terang).
final StateProvider<ThemeMode> themeModeProvider =
    StateProvider<ThemeMode>((ref) => ThemeMode.light);

/// Baca ThemeMode tersimpan dari database (dipanggil sekali saat startup).
Future<ThemeMode> readStoredThemeMode(WidgetRef ref) async {
  final SettingsRepository repo = ref.read(settingsRepositoryProvider);
  final String? value = await repo.get(SettingsRepository.keyThemeMode);
  switch (value) {
    case 'dark':
      return ThemeMode.dark;
    case 'system':
      return ThemeMode.system;
    default:
      return ThemeMode.light;
  }
}

/// String yang disimpan di database untuk sebuah ThemeMode.
String themeModeToString(ThemeMode mode) {
  switch (mode) {
    case ThemeMode.dark:
      return 'dark';
    case ThemeMode.system:
      return 'system';
    case ThemeMode.light:
      return 'light';
  }
}
