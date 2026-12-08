import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monseeva/core/providers.dart';
import 'package:monseeva/core/theme/app_theme.dart';
import 'package:monseeva/core/theme/theme_mode_provider.dart';
import 'package:monseeva/data/database/app_database.dart';
import 'package:monseeva/features/settings/settings_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('Pengaturan menampilkan aksi backup & pulihkan', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          themeModeProvider.overrideWith((ref) => ThemeMode.light),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Backup data'), findsOneWidget);
    expect(find.text('Pulihkan data'), findsOneWidget);
  });
}
