# Monseeva - Development Task List

## 📋 Overview

Task list ini mengatur semua pekerjaan development sesuai PRD dan spesifikasi desain. Prioritas adalah **MVP dulu** (fitur minimal), baru expand ke fitur lanjutan.

> **Lihat `STATUS.md` untuk status terverifikasi (jujur).**
> Kondisi saat ini: `flutter test` 81/81 lulus, `dart analyze` 0 error/0 warning/0 info.

---

## 🗺️ Pembagian Phase

| Phase | Isi | Status |
|-------|-----|--------|
| Phase 1 | Design mockup HTML (`mockup/index.html`) | ✅ Selesai |
| Phase 2 | Theme & widget Flutter | ✅ Selesai |
| Phase 3 | Layar Flutter + data layer + tests | ✅ Selesai |
| Phase 4 | Build Android (APK release + signing) | ✅ Selesai |
| Phase 5 | Fitur lanjutan (budget, insight, goals, settings, CSV) | ✅ Selesai |
| Phase 6 | P0 kesiapan jual (onboarding, income, backup, dark mode, filter) | ✅ Selesai |
| Phase 7 | Backend sync Supabase (auth + sync + RLS) | 🚧 Fondasi selesai |

---

## ✅ Phase 1: Design Mockup (SELESAI)

- [x] `mockup/index.html` — 4 layar: Onboarding, Dashboard, Riwayat, Input
- [x] Warna: biru `#4C6FFF` + gradient hijau-pink-ungu
- [x] Gaya mengikuti referensi Upstream (kartu rounded, angka besar, donut, pill toggle)
- [ ] (opsional) tambah layar Budget & Goals saat masuk Phase 5

---

## ✅ Phase 2: Theme & Widgets (SELESAI)

- [x] `lib/core/theme/app_colors.dart`
- [x] `lib/core/theme/app_typography.dart`
- [x] `lib/core/theme/app_spacing.dart`
- [x] `lib/core/theme/app_theme.dart`
- [x] `lib/core/widgets/metric_card.dart`
- [x] `lib/core/widgets/hero_balance_card.dart`
- [x] `lib/core/widgets/donut_breakdown.dart`
- [x] `lib/core/widgets/pill_toggle.dart`
- [x] `lib/core/widgets/category_avatar.dart`
- [x] `lib/core/widgets/transaction_card.dart`
- [x] `lib/core/utils/rupiah_formatter.dart`

---

## ✅ Phase 3: Layar + Data Layer (SELESAI)

- [x] `lib/data/database/app_database.dart` (Drift: Categories, Transactions, AppSettings)
- [x] Generate kode Drift (`app_database.g.dart`)
- [x] `lib/data/repositories/transaction_repository.dart`
- [x] `lib/data/repositories/category_repository.dart` (+ seed 9 kategori)
- [x] `lib/core/providers.dart`, `lib/core/summary_providers.dart`
- [x] Onboarding screen
- [x] Home shell (bottom nav + FAB)
- [x] Dashboard screen (hero, metrik, donut, toggle bulan)
- [x] History screen (grouping tanggal, swipe delete, tap edit)
- [x] Input sheet (tipe, kategori, preset, keypad)
- [x] `test/repository_test.dart` — 4 tes lulus
- [x] `test/widget_smoke_test.dart` — 3 tes lulus

---

## ✅ Phase 4: Build Android (SELESAI)

- [x] Install Android cmdline-tools (`.../sdk/cmdline-tools/latest/`)
- [x] `flutter doctor --android-licenses` → semua license accepted
- [x] Install JDK 17 (Temurin) untuk Gradle/AGP
- [x] `flutter create --platforms=android --org id.monseeva`
- [x] applicationId `id.monseeva.app` + label "Monseeva"
- [x] Keystore release (`android/monseeva-release.jks`) + `android/key.properties` (git-ignored)
- [x] `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk` (~56.5 MB)
- [ ] Uji install di device/emulator nyata
- Alternatif cepat desktop: `flutter run -d windows`

---

## ✅ Phase 5: Fitur Lanjutan (SELESAI)

### Budget per Kategori ✅
- [x] Tabel `budgets` + `budget_repository.dart`
- [x] Widget progress bar (warna dinamis hijau/oranye/merah)
- [x] Modal set budget bulanan (`set_budget_sheet.dart`)
- [x] Warning 80% / danger 100%
- [x] Layar Budget + tab navigasi + toggle bulan
- [x] Ringkasan total terpakai vs total limit
- [x] Test: 4 repository + 2 widget → lulus

### Insight Otomatis ✅
- [x] Engine pola belanja (`insight_engine.dart`)
- [x] Kalimat bahasa Indonesia yang ramah + kartu di dashboard
- [x] Test: 6 tes → lulus

### Target Menabung (Goals) ✅
- [x] Tabel `goals` + `schemaVersion 2` + migrasi v1→v2
- [x] `goal_repository.dart` + model `Goal`
- [x] Kartu goal + progress + tab "Target"
- [x] Tambah dana cepat (`addToSaved`, anti-negatif)
- [x] Test: 7 tes repo + 1 tes migrasi → lulus

### Pengaturan & Dark Mode ✅
- [x] `settings_repository.dart` (get/set/watch + `clearAllData`)
- [x] Tema (terang/gelap/sistem) persisten
- [x] Layar Pengaturan (ikon gear di header)
- [x] Hapus semua data dengan konfirmasi

### Backup
- [x] Export CSV (`csv_exporter.dart`) + test 7 tes → lulus
- [ ] Backup/restore file penuh (opsional, nanti)

### Notifikasi
- [ ] Pengingat harian (dependency titip dihapus di V1.1; tambah ulang bila perlu)

### Cloud Sync (arsitektur sudah siap)
- [ ] Endpoint + auth
- [ ] Sinkronisasi pakai `syncStatus`/`updatedAt`/`deletedAt`

---

## ✅ Phase 6: P0 Kesiapan Jual (SELESAI)

- [x] Onboarding persisten (hanya muncul sekali)
- [x] Kategori pemasukan `Uang Saku` + fallback database lama
- [x] Backup/restore JSON penuh + share CSV
- [x] Dark mode konsisten di semua layar & bottom sheet
- [x] Filter riwayat bulan/kategori + pull-to-refresh
- [x] `allCategoriesProvider` agar kategori arsip tetap tampil di riwayat
- [x] Test baru: backup, filter, dark mode, onboarding, settings
- [x] `dart analyze` 0 error/0 warning/0 info
- [x] Build AAB release (`app-release.aab`, targetSdk 36)

### Lanjutan (belum)
- [ ] Ikon aplikasi & splash screen
- [ ] Tanggal transaksi bisa diubah saat input
- [ ] UI kelola kategori custom (tambah/ubah/arsip)
- [ ] Pengingat harian (notifikasi)
- [ ] AdMob banner + premium bebas iklan
- [ ] Kebijakan privasi, data safety, Play listing

---

## 🚧 Phase 7: Backend Sync Supabase

- [x] Skema lokal v4 (`updatedAt`, `deletedAt`, `syncStatus`)
- [x] ID deterministik kategori default & budget
- [x] Migrasi v1→v4 + soft delete budget + repair database v3
- [x] SQL Supabase + RLS + Edge Function hapus akun
- [x] Auth email/password + layar Akun & Sinkronisasi
- [x] Sync engine dua arah + test fake API (6 skenario)
- [x] Draft `PRIVACY.md` + panduan `supabase/README.md`
- [ ] Buat project Supabase nyata + jalankan migration
- [ ] Deploy Edge Function `delete-account`
- [ ] Uji sync dua perangkat dengan `--dart-define`
- [ ] Finalisasi Play Data Safety & halaman hapus akun

---

## 🚧 Phase 8: Auth Flow Wajib (V1.4)

- [x] StartupGate: onboarding → login wajib → Home
- [x] Onboarding 3 halaman + tombol per halaman
- [x] AuthGate dengan `supabase_auth_ui` (Google + email)
- [x] Localization Indonesia untuk widget auth
- [x] Nama panggilan di sapaan dashboard
- [x] Sync otomatis saat login + mismatch screen
- [x] Deep link Android `id.monseeva.app://login-callback`
- [x] RLS test SQL (`supabase/tests/rls_test.sql`)
- [x] Jalankan `supabase test db` → 7/7 PASS (lokal)
- [ ] Setup Google OAuth di Google Cloud + Supabase
- [ ] Uji login Google di Android nyata
- [ ] Finalisasi email confirmation & privacy policy

---

## 📝 Notes

- Web build tidak didukung (Drift pakai `dart:ffi`); app ini native.
- `prefer_const_constructors` info masih ada (kosmetik, non-blocking).
- Gunakan semantic commit: `feat:`, `fix:`, `chore:`, `docs:`.

