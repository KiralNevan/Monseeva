import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../home/app_home_shell.dart';
import 'onboarding_screen.dart';

/// Penentu layar awal: onboarding sekali, lalu langsung beranda.
class OnboardingGate extends ConsumerWidget {
  const OnboardingGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(onboardedProvider).when(
          loading: () => const _GateSplash(),
          error: (Object error, StackTrace stackTrace) =>
              const OnboardingScreen(),
          data: (bool done) =>
              done ? const AppHomeShell() : const OnboardingScreen(),
        );
  }
}

class _GateSplash extends StatelessWidget {
  const _GateSplash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
