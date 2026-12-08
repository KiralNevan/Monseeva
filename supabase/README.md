# Supabase Setup — Monseeva Sync

Backend memakai Supabase (Postgres + Auth + RLS). Aplikasi tetap bisa
dipakai tanpa konfigurasi ini (mode lokal).

## 1. Buat project

1. Daftar/masuk ke [supabase.com](https://supabase.com).
2. New project → pilih region **Southeast Asia (Singapore)**.
3. Simpan **Project URL** dan **publishable key** (atau anon key lama).

## 2. Jalankan migration

Buka **SQL Editor** di Supabase, copy isi
`supabase/migrations/20261208000000_init.sql`, lalu Run.

Verifikasi:

- Tabel `categories`, `transactions`, `budgets`, `goals` muncul.
- RLS aktif di keempat tabel.
- Kebijakan `*_own_rows` ada.

## 3. Deploy Edge Function hapus akun

Install Supabase CLI, lalu dari root repo:

```bash
supabase login
supabase link --project-ref <project-ref>
supabase functions deploy delete-account
```

Function memakai `SUPABASE_SERVICE_ROLE_KEY` yang otomatis tersedia sebagai
environment variable di Supabase. **Jangan** menaruh key itu di aplikasi atau
repo.

## 4. Jalankan aplikasi

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=xxxx
```

Untuk build release:

```bash
flutter build appbundle --release \
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=xxxx
```

## 5. Auth

Login **wajib** setelah onboarding. Aplikasi memakai `supabase_auth_ui`.

- Email/password aktif secara default.
- Untuk development, matikan **Confirm email** di
  Authentication → Providers → Email agar tidak perlu klik link.
- Untuk produksi, aktifkan konfirmasi email dan atur template email.
- Nama panggilan dikirim sebagai metadata `full_name` saat daftar.

### Google OAuth

1. Google Cloud Console → buat **OAuth Client ID** tipe **Web application**.
2. Authorized redirect URI:
   `https://<project-ref>.supabase.co/auth/v1/callback`
3. Supabase → Authentication → Providers → Google → isi Client ID + Secret.
4. Supabase → Authentication → URL Configuration:
   - Site URL: `https://<project-ref>.supabase.co`
   - Redirect URL: `id.monseeva.app://login-callback`
5. Jalankan app dengan:
   ```bash
   --dart-define=GOOGLE_AUTH_ENABLED=true
   ```
6. Untuk development di Windows, tombol Google disembunyikan; pakai email.
   Uji Google di device Android nyata.

## 6. RLS test

```bash
supabase start
supabase test db
```

Test ada di `supabase/tests/rls_test.sql` dan memastikan user hanya bisa
membaca/mengubah datanya sendiri. Butuh Docker + Supabase CLI.

## 7. Keamanan

- Anon/publishable key boleh ada di app (public); RLS membatasi data per user.
- Service role key hanya di Edge Function/secret, tidak pernah di Flutter.
- Jangan commit `.env`, key, atau service role.
- Uji RLS: login sebagai user A, pastikan tidak bisa membaca data user B.

## 8. Hapus akun

- Tombol di aplikasi memanggil Edge Function `delete-account`.
- Sediakan juga halaman web berisi instruksi hapus akun (syarat Google Play).
  Halaman privacy policy bisa memuat instruksi ini.
