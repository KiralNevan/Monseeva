import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/backend/auth_service.dart';
import '../../core/backend/sync_service.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_context.dart';
import '../../data/repositories/settings_repository.dart';

/// Layar akun & sinkronisasi. Login bersifat opsional.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _registerMode = false;
  bool _busy = false;
  String? _error;
  DateTime? _lastSyncAt;

  @override
  void initState() {
    super.initState();
    // Hanya baca DB kalau backend sync benar-benar aktif (bukan mode test).
    if (ref.read(syncServiceProvider) != null) {
      _loadLastSync();
    }
  }

  Future<void> _loadLastSync() async {
    final String? value = await ref
        .read(settingsRepositoryProvider)
        .get(SettingsRepository.keyLastSyncAt);
    if (!mounted) return;
    setState(() {
      _lastSyncAt = value == null ? null : DateTime.tryParse(value)?.toLocal();
    });
  }

  String get _lastSyncText {
    if (_lastSyncAt == null) return 'Belum pernah sync di perangkat ini.';
    final DateTime value = _lastSyncAt!;
    try {
      return 'Terakhir sync: '
          '${DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(value)}';
    } catch (_) {
      return 'Terakhir sync: '
          '${DateFormat('d MMM yyyy, HH:mm').format(value)}';
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String email = _email.text.trim();
    final String password = _password.text;
    if (!email.contains('@')) {
      setState(() => _error = 'Email belum valid.');
      return;
    }
    if (password.length < 6) {
      setState(() => _error = 'Password minimal 6 karakter.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    final AuthService auth = ref.read(authServiceProvider);
    try {
      if (_registerMode) {
        final bool active = await auth.signUp(
          email: email,
          password: password,
        );
        if (!active && mounted) {
          setState(() => _registerMode = false);
          _snack('Akun dibuat. Cek email untuk konfirmasi, lalu masuk.');
        }
      } else {
        await auth.signIn(email: email, password: password);
      }
      final AppUser? user = auth.currentUser;
      if (user != null) {
        await _syncNow(user);
      }
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = 'Terjadi kesalahan: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _syncNow(AppUser user) async {
    final SyncService? service = ref.read(syncServiceProvider);
    if (service == null) {
      _snack('Backend sync belum aktif di build ini.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final SyncResult result = await service.sync(userId: user.id);
      if (!mounted) return;
      setState(() => _lastSyncAt = result.finishedAt);
      _snack(
        'Tersinkron: ${result.pulled} data masuk, '
        '${result.pushed} data keluar.',
      );
    } on SyncAccountMismatch catch (e) {
      await _handleAccountMismatch(e.toString());
    } on SyncAuthRequired {
      if (mounted) {
        setState(() => _error = 'Sesi login habis. Silakan masuk lagi.');
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Gagal sync: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handleAccountMismatch(String message) async {
    if (!mounted) return;
    final bool? reset = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Akun berbeda'),
        content: Text(
          '$message\n\nHapus data lokal di perangkat ini lalu mulai dengan '
          'akun baru? Pastikan kamu sudah punya backup.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Hapus data lokal',
              style: TextStyle(color: AppColors.dangerRed),
            ),
          ),
        ],
      ),
    );
    if (reset != true) return;
    await ref.read(settingsRepositoryProvider).clearAllLocalData();
    if (!mounted) return;
    Navigator.of(context).popUntil((Route<void> route) => route.isFirst);
  }

  Future<void> _resetPassword() async {
    final String email = _email.text.trim();
    if (!email.contains('@')) {
      setState(() => _error = 'Isi email dulu untuk reset password.');
      return;
    }
    try {
      await ref.read(authServiceProvider).sendPasswordReset(email);
      _snack('Link reset password sudah dikirim ke email.');
    } on AuthFailure catch (e) {
      _snack(e.message);
    }
  }

  Future<void> _signOut() async {
    await ref.read(authServiceProvider).signOut();
    if (!mounted) return;
    Navigator.of(context).popUntil((Route<void> route) => route.isFirst);
    _snack('Kamu sudah keluar.');
  }

  Future<void> _deleteAccount() async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Hapus akun?'),
        content: const Text(
          'Semua data di cloud dan di perangkat ini akan dihapus permanen. '
          'Tindakan ini tidak bisa dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Hapus permanen',
              style: TextStyle(color: AppColors.dangerRed),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _busy = true);
    try {
      await ref.read(authServiceProvider).deleteAccount();
      await ref.read(settingsRepositoryProvider).clearAllLocalData();
      if (!mounted) return;
      Navigator.of(context).popUntil((Route<void> route) => route.isFirst);
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = 'Gagal menghapus akun: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool configured = ref.watch(backendConfiguredProvider);
    final AsyncValue<AppUser?> auth = ref.watch(authStateProvider);

    return Scaffold(
      backgroundColor: context.appBackground,
      appBar: AppBar(
        backgroundColor: context.appBackground,
        elevation: 0,
        title: const Text('Akun & Sinkronisasi'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.x2xl,
          ),
          children: [
            if (!configured)
              _infoCard(
                icon: Icons.cloud_off_outlined,
                title: 'Backend belum aktif',
                message:
                    'Build ini berjalan mode lokal. Semua data tetap aman di '
                    'HP dan aplikasi bisa dipakai normal.',
              )
            else
              auth.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(AppSpacing.x2xl),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (Object e, _) => _infoCard(
                  icon: Icons.error_outline,
                  title: 'Gagal memuat akun',
                  message: '$e',
                ),
                data: (AppUser? user) =>
                    user == null ? _authForm() : _signedIn(user),
              ),
          ],
        ),
      ),
    );
  }

  Widget _authForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _infoCard(
          icon: Icons.cloud_outlined,
          title: 'Sinkronisasi opsional',
          message:
              'Data keuangan tetap tersimpan di HP. Login hanya dipakai untuk '
              'mencadangkan dan menyinkronkan data antar perangkat.',
        ),
        const SizedBox(height: AppSpacing.lg),
        SegmentedButton<bool>(
          segments: const <ButtonSegment<bool>>[
            ButtonSegment<bool>(value: false, label: Text('Masuk')),
            ButtonSegment<bool>(value: true, label: Text('Daftar')),
          ],
          selected: <bool>{_registerMode},
          onSelectionChanged: _busy
              ? null
              : (Set<bool> value) {
                  setState(() {
                    _registerMode = value.first;
                    _error = null;
                  });
                },
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          key: const Key('account_email'),
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: 'Email',
            hintText: 'nama@email.com',
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          key: const Key('account_password'),
          controller: _password,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Password',
            hintText: 'Minimal 6 karakter',
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            _error!,
            style: AppTypography.smallLabel.copyWith(
              color: AppColors.dangerRed,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.base),
        ElevatedButton(
          key: const Key('account_submit'),
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(_registerMode ? 'Daftar' : 'Masuk'),
        ),
        if (!_registerMode)
          TextButton(
            onPressed: _busy ? null : _resetPassword,
            child: const Text('Lupa password?'),
          ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Dengan membuat akun, kamu menyetujui data keuangan disimpan di '
          'server sync. Tanpa akun, data hanya ada di perangkat ini.',
          style: AppTypography.smallLabel.copyWith(
            color: context.appTextSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _signedIn(AppUser user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _infoCard(
          icon: Icons.verified_user_outlined,
          title: 'Login aktif',
          message: user.email,
        ),
        const SizedBox(height: AppSpacing.lg),
        _syncCard(user),
        const SizedBox(height: AppSpacing.lg),
        OutlinedButton(
          key: const Key('account_signout'),
          onPressed: _busy ? null : _signOut,
          child: const Text('Keluar'),
        ),
        const SizedBox(height: AppSpacing.md),
        TextButton(
          onPressed: _busy ? null : _deleteAccount,
          child: const Text(
            'Hapus akun',
            style: TextStyle(color: AppColors.dangerRed),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            _error!,
            style: AppTypography.smallLabel.copyWith(
              color: AppColors.dangerRed,
            ),
          ),
        ],
      ],
    );
  }

  Widget _syncCard(AppUser user) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.sync_outlined, color: AppColors.primary),
              SizedBox(width: AppSpacing.sm),
              Text('Sinkronisasi', style: AppTypography.cardTitle),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _lastSyncText,
            style: AppTypography.body.copyWith(
              color: context.appTextSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              key: const Key('account_sync_now'),
              onPressed: _busy ? null : () => _syncNow(user),
              icon: _busy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.sync, size: 18),
              label: Text(_busy ? 'Menyinkronkan...' : 'Sync sekarang'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 28),
          const SizedBox(height: AppSpacing.md),
          Text(title, style: AppTypography.cardTitle),
          const SizedBox(height: 4),
          Text(
            message,
            style: AppTypography.body.copyWith(color: context.appTextSecondary),
          ),
        ],
      ),
    );
  }
}
