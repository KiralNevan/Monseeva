import 'package:supabase_flutter/supabase_flutter.dart';

/// User yang sedang login.
class AppUser {
  final String id;
  final String email;
  final String name;

  const AppUser({
    required this.id,
    required this.email,
    this.name = '',
  });
}

/// Error auth dengan pesan yang aman ditampilkan ke user.
class AuthFailure implements Exception {
  final String message;

  const AuthFailure(this.message);

  @override
  String toString() => message;
}

/// Kontrak auth supaya UI bisa dites dengan fake service.
abstract class AuthService {
  bool get isConfigured;

  AppUser? get currentUser;

  Stream<AppUser?> get authStateChanges;

  Future<void> signIn({
    required String email,
    required String password,
  });

  /// Mengembalikan true jika sesi langsung aktif. False berarti user perlu
  /// konfirmasi email (tergantung pengaturan Supabase).
  Future<bool> signUp({
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<void> sendPasswordReset(String email);

  Future<void> deleteAccount();
}

class DisabledAuthService implements AuthService {
  const DisabledAuthService();

  @override
  bool get isConfigured => false;

  @override
  AppUser? get currentUser => null;

  @override
  Stream<AppUser?> get authStateChanges => Stream<AppUser?>.value(null);

  AuthFailure get _notConfigured =>
      const AuthFailure('Backend belum dikonfigurasi di build ini.');

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    throw _notConfigured;
  }

  @override
  Future<bool> signUp({
    required String email,
    required String password,
  }) async {
    throw _notConfigured;
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<void> sendPasswordReset(String email) async {
    throw _notConfigured;
  }

  @override
  Future<void> deleteAccount() async {
    throw _notConfigured;
  }
}

class SupabaseAuthService implements AuthService {
  SupabaseAuthService(this._client);

  final SupabaseClient _client;

  @override
  bool get isConfigured => true;

  @override
  AppUser? get currentUser => _mapUser(_client.auth.currentUser);

  @override
  Stream<AppUser?> get authStateChanges async* {
    yield currentUser;
    yield* _client.auth.onAuthStateChange.map(
      (AuthState state) => _mapUser(state.session?.user),
    );
  }

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
    } on AuthException catch (e) {
      throw AuthFailure(_friendlyMessage(e.message));
    }
  }

  @override
  Future<bool> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final AuthResponse response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
      );
      return response.session != null;
    } on AuthException catch (e) {
      throw AuthFailure(_friendlyMessage(e.message));
    }
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email.trim());
    } on AuthException catch (e) {
      throw AuthFailure(_friendlyMessage(e.message));
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      final FunctionResponse response =
          await _client.functions.invoke('delete-account');
      if (response.status >= 400) {
        throw const AuthFailure('Gagal menghapus akun. Coba lagi.');
      }
      await _client.auth.signOut();
    } on AuthFailure {
      rethrow;
    } on FunctionException catch (e) {
      throw AuthFailure(
        'Gagal menghapus akun: ${e.details ?? e.reasonPhrase ?? 'kesalahan server'}',
      );
    } catch (e) {
      throw AuthFailure('Gagal menghapus akun: $e');
    }
  }

  AppUser? _mapUser(User? user) {
    if (user == null) return null;
    final Map<String, dynamic> meta = user.userMetadata ?? <String, dynamic>{};
    final String email = user.email ?? '';
    final String rawName = (meta['full_name'] ?? meta['name'] ?? '').toString();
    final String fallback = email.contains('@') ? email.split('@').first : '';
    return AppUser(
      id: user.id,
      email: email,
      name: rawName.trim().isEmpty ? fallback : rawName.trim(),
    );
  }

  String _friendlyMessage(String message) {
    final String lower = message.toLowerCase();
    if (lower.contains('invalid login credentials')) {
      return 'Email atau password salah.';
    }
    if (lower.contains('already registered')) {
      return 'Email sudah terdaftar. Coba masuk.';
    }
    if (lower.contains('password should be at least')) {
      return 'Password minimal 6 karakter.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Email belum dikonfirmasi. Cek inbox kamu.';
    }
    if (lower.contains('rate limit')) {
      return 'Terlalu banyak percobaan. Coba lagi nanti.';
    }
    return message;
  }
}
