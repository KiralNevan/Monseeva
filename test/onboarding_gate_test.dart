import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monseeva/core/providers.dart';
import 'package:monseeva/core/theme/app_theme.dart';
import 'package:monseeva/data/models.dart';
import 'package:monseeva/features/home/app_home_shell.dart';
import 'package:monseeva/features/onboarding/onboarding_gate.dart';
import 'package:monseeva/features/onboarding/onboarding_screen.dart';

void main() {
  testWidgets('menampilkan onboarding jika belum pernah selesai', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardedProvider.overrideWith((ref) => Stream<bool>.value(false)),
          bootstrapProvider.overrideWithValue(() async {}),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const OnboardingGate(),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Monseeva'), findsOneWidget);
  });

  testWidgets('menampilkan beranda jika onboarding sudah selesai', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardedProvider.overrideWith((ref) => Stream<bool>.value(true)),
          categoriesProvider.overrideWith(
            (ref) => Stream.value(<Category>[]),
          ),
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
          home: const OnboardingGate(),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(AppHomeShell), findsOneWidget);
    expect(find.text('Hai!'), findsOneWidget);
  });
}
