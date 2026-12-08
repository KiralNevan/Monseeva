import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monseeva/core/backend/auth_service.dart';
import 'package:monseeva/core/localization/auth_ui_localizations.dart';
import 'package:monseeva/core/providers.dart';
import 'package:monseeva/core/theme/app_theme.dart';
import 'package:monseeva/data/models.dart';
import 'package:monseeva/features/auth/auth_gate_screen.dart';
import 'package:monseeva/features/auth/backend_unavailable_screen.dart';
import 'package:monseeva/features/home/app_home_shell.dart';
import 'package:monseeva/features/onboarding/onboarding_screen.dart';
import 'package:monseeva/features/startup/startup_gate.dart';
import 'package:supabase_auth_ui/supabase_auth_ui.dart';

void main() {
  Future<void> pumpGate(
    WidgetTester tester, {
    required bool onboarded,
    required bool backendAvailable,
    AppUser? user,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardedProvider
              .overrideWith((ref) => Stream<bool>.value(onboarded)),
          backendAvailableProvider.overrideWithValue(backendAvailable),
          authStateProvider.overrideWith((ref) => Stream<AppUser?>.value(user)),
          categoriesProvider.overrideWith((ref) => Stream.value(<Category>[])),
          allCategoriesProvider.overrideWith(
            (ref) => Stream.value(<Category>[]),
          ),
          allTransactionsProvider.overrideWith(
            (ref) => Stream.value(<Transaction>[]),
          ),
          allBudgetsProvider.overrideWith((ref) => Stream.value(<Budget>[])),
          allGoalsProvider.overrideWith((ref) => Stream.value(<Goal>[])),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('id'),
          supportedLocales: const <Locale>[Locale('id'), Locale('en')],
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            IdAuthLocalizationsDelegate(),
            ...SupabaseAuthUILocalizations.localizationsDelegates,
          ],
          home: const StartupGate(),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('menampilkan onboarding jika belum selesai', (
    WidgetTester tester,
  ) async {
    await pumpGate(
      tester,
      onboarded: false,
      backendAvailable: true,
    );

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Monseeva'), findsOneWidget);
  });

  testWidgets('menampilkan layar backend-off jika Supabase tidak aktif', (
    WidgetTester tester,
  ) async {
    await pumpGate(
      tester,
      onboarded: true,
      backendAvailable: false,
    );

    expect(find.byType(BackendUnavailableScreen), findsOneWidget);
    expect(find.text('Backend belum aktif'), findsOneWidget);
  });

  testWidgets('setelah onboarding wajib menampilkan auth', (
    WidgetTester tester,
  ) async {
    await pumpGate(
      tester,
      onboarded: true,
      backendAvailable: true,
    );

    expect(find.byType(AuthGateScreen), findsOneWidget);
    expect(find.text('Masuk ke Monseeva'), findsOneWidget);
  });

  testWidgets('user yang sudah login langsung masuk beranda', (
    WidgetTester tester,
  ) async {
    await pumpGate(
      tester,
      onboarded: true,
      backendAvailable: true,
      user: const AppUser(
        id: 'u1',
        email: 'kiral@example.com',
        name: '',
      ),
    );

    expect(find.byType(AppHomeShell), findsOneWidget);
    expect(find.text('Hai!'), findsOneWidget);
  });
}
