import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:supabase_auth_ui/supabase_auth_ui.dart';

/// Terjemahan Bahasa Indonesia untuk widget `supabase_auth_ui`.
class IdAuthLocalizations extends SupabaseAuthUILocalizations {
  IdAuthLocalizations(super.locale);

  @override
  String get enterEmail => 'Masukkan email';

  @override
  String get validEmailError => 'Email belum valid';

  @override
  String get enterPassword => 'Masukkan password';

  @override
  String get passwordLengthError => 'Password minimal 6 karakter';

  @override
  String get signIn => 'Masuk';

  @override
  String get signUp => 'Daftar';

  @override
  String get forgotPassword => 'Lupa password?';

  @override
  String get dontHaveAccount => 'Belum punya akun? Daftar';

  @override
  String get haveAccount => 'Sudah punya akun? Masuk';

  @override
  String get sendPasswordReset => 'Kirim email reset password';

  @override
  String get passwordResetSent => 'Email reset password sudah dikirim';

  @override
  String get backToSignIn => 'Kembali ke masuk';

  @override
  String get unexpectedError => 'Terjadi kesalahan. Coba lagi.';

  @override
  String get requiredFieldError => 'Wajib diisi';

  @override
  String get confirmPasswordError => 'Password tidak sama';

  @override
  String get confirmPassword => 'Konfirmasi password';

  @override
  String get enterOtpCode => 'Masukkan kode OTP';

  @override
  String get enterNewPassword => 'Masukkan password baru';

  @override
  String get changePassword => 'Ubah password';

  @override
  String get passwordChangedSuccess => 'Password berhasil diubah';

  @override
  String get otpCodeError => 'Kode OTP salah';

  @override
  String get otpDisabledError => 'OTP tidak aktif';

  @override
  String get enterPhoneNumber => 'Masukkan nomor HP';

  @override
  String get validPhoneNumberError => 'Nomor HP belum valid';

  @override
  String get continueWithMagicLink => 'Lanjut dengan magic link';

  @override
  String get checkYourEmail => 'Cek inbox email kamu';

  @override
  String get successSignInMessage => 'Berhasil masuk';

  @override
  String get updatePassword => 'Perbarui password';

  @override
  String get enterOneTimeCode => 'Masukkan kode';

  @override
  String get enterCodeSent => 'Masukkan kode yang dikirim';

  @override
  String get verifyPhone => 'Verifikasi HP';

  @override
  String continueWithProvider(String provider) => 'Lanjut dengan $provider';
}

class IdAuthLocalizationsDelegate
    extends LocalizationsDelegate<SupabaseAuthUILocalizations> {
  const IdAuthLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'id';

  @override
  Future<SupabaseAuthUILocalizations> load(Locale locale) {
    return SynchronousFuture<SupabaseAuthUILocalizations>(
      IdAuthLocalizations(locale.languageCode),
    );
  }

  @override
  bool shouldReload(IdAuthLocalizationsDelegate old) => false;
}
