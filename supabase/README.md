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

- Email/password aktif secara default.
- Untuk development, matikan **Confirm email** di
  Authentication → Providers → Email agar tidak perlu klik link.
- Untuk produksi, aktifkan konfirmasi email dan atur template email.
- Tambahkan URL aplikasi ke **Authentication → URL Configuration** bila
  memakai deep link reset password.

## 6. Keamanan

- Anon/publishable key boleh ada di app (public); RLS membatasi data per user.
- Service role key hanya di Edge Function/secret, tidak pernah di Flutter.
- Jangan commit `.env`, key, atau service role.
- Uji RLS: login sebagai user A, pastikan tidak bisa membaca data user B.

## 7. Hapus akun

- Tombol di aplikasi memanggil Edge Function `delete-account`.
- Sediakan juga halaman web berisi instruksi hapus akun (syarat Google Play).
  Halaman privacy policy bisa memuat instruksi ini.
