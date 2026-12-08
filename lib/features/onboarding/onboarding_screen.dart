import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_context.dart';
import '../../data/repositories/settings_repository.dart';

/// Layar pembuka / onboarding.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;
  bool _seeding = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() => _seeding = true);
    try {
      await ref.read(bootstrapProvider)();
      await ref
          .read(settingsRepositoryProvider)
          .set(SettingsRepository.keyOnboarded, 'true');
      // StartupGate mendengarkan setting di atas dan otomatis
      // mengganti layar ke Auth.
    } catch (e) {
      if (!mounted) return;
      setState(() => _seeding = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyiapkan data: $e')),
      );
    }
  }

  void _nextPage() {
    if (_page >= 2) return;
    _controller.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.x2xl),
              child: Column(
                children: [
                  Expanded(
                    child: PageView(
                      controller: _controller,
                      onPageChanged: (int i) => setState(() => _page = i),
                      children: const [
                        _OnboardPage(
                          icon: Icons.account_balance_wallet_outlined,
                          imagePath: 'assets/monseeva_logo.png',
                          title: 'Monseeva',
                          subtitle: 'Kelola keuanganmu\njadi lebih santai',
                        ),
                        _OnboardPage(
                          icon: Icons.bolt_outlined,
                          title: 'Catat Super Cepat',
                          subtitle:
                              'Catat pemasukan & pengeluaran\ndalam hitungan detik',
                        ),
                        _OnboardPage(
                          icon: Icons.shield_outlined,
                          title: 'Akunmu, Datamu',
                          subtitle:
                              'Akun wajib untuk menyimpan cadangan\ndan sync antar perangkat',
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List<Widget>.generate(3, (int i) {
                      final bool active = i == _page;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active ? AppColors.primary : context.appBorder,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed:
                          _seeding ? null : (_page < 2 ? _nextPage : _start),
                      child: _seeding
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(_page < 2 ? 'Lanjut' : 'Mulai'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Akun wajib • Data bisa dipulihkan',
                    style: AppTypography.smallLabel
                        .copyWith(color: context.appTextSecondary),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: TextButton(
                onPressed: _seeding ? null : _start,
                child: const Text('Lewati'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardPage extends StatelessWidget {
  final IconData icon;
  final String? imagePath;
  final String title;
  final String subtitle;

  const _OnboardPage({
    required this.icon,
    this.imagePath,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: [AppColors.gradientStart, AppColors.gradientEnd],
            ),
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: AppColors.gradientStart.withValues(alpha: 0.25),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: imagePath != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: Image.asset(
                      imagePath!,
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                    ),
                  )
                : Icon(icon, size: 64, color: Colors.white),
          ),
        ),
        const SizedBox(height: AppSpacing.x2xl),
        Text(
          title,
          style: AppTypography.pageTitle.copyWith(fontSize: 32),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.base),
        Text(
          subtitle,
          style: AppTypography.body.copyWith(
            color: context.appTextSecondary,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
