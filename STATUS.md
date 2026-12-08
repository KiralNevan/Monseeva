# Monseeva — Status & Phases

Dokumen ini mencatat pembagian phase kerja dan status aktual (jujur, terverifikasi).

Terakhir diverifikasi: `flutter test` **81/81 lulus**, `dart analyze` **0 error / 0 warning / 0 info**. Build AAB release **sukses** (58,8 MB, `versionName 1.4.0`, `versionCode 5`, `targetSdk 36`), dibangun dengan `SUPABASE_URL`/publishable key; Google auth masih off. Skema lokal **v4** (termasuk repair migration untuk database v3 dari build lain). Catatan: build di mesin ini memakai **debug signing** karena `key.properties`/keystore tidak ikut repo; untuk Play Store pasang upload key.

---

## Phase 1 — Design Mockup (SELESAI)

- `mockup/index.html` — preview visual 4 layar (Onboarding, Dashboard, Riwayat, Input)
- Cara lihat: buka file `mockup/index.html` di browser (double-click)
- Gaya: mengikuti referensi Upstream — kartu rounded di kanvas terang, angka besar tebal, badge tren, donut chart, pill toggle
- Warna: biru santai `#4C6FFF` + gradient hijau-pink-ungu `#3FB984 → #F0679E → #9B6DFF`

**Revisi desain dilakukan di sini dulu (paling cepat & murah), baru diterapkan ke Flutter.**

---

## Phase 2 — Theme & Widgets Flutter (SELESAI)

- `lib/core/theme/` — `app_colors`, `app_typography`, `app_spacing`, `app_theme`
- `lib/core/widgets/` — `metric_card`, `hero_balance_card`, `donut_breakdown`, `pill_toggle`, `category_avatar`, `transaction_card`
- `lib/core/utils/rupiah_formatter.dart`
- Status: `dart analyze` bersih

---

## Phase 3 — Layar Flutter (SELESAI)

- `lib/features/onboarding/onboarding_screen.dart` (seed kategori saat mulai)
- `lib/features/home/app_home_shell.dart` (bottom nav + FAB)
- `lib/features/dashboard/dashboard_screen.dart`
- `lib/features/history/history_screen.dart` (grouping per tanggal, swipe delete, edit)
- `lib/features/transactions/input_sheet.dart` (keypad, preset, kategori, tipe)
- `lib/core/providers.dart`, `lib/core/summary_providers.dart`
- Data layer: `lib/data/database/app_database.dart` (Drift) + repositories

**Verifikasi:**
- `test/repository_test.dart` — 4 tes (seeding, create/read, soft delete, update) → **lulus**
- `test/widget_smoke_test.dart` — 3 tes (dashboard render, riwayat empty, riwayat berisi data) → **lulus**

---

## Phase 4 — Build Android (SELESAI)

Setup yang sudah dilakukan:

1. `cmdline-tools` dipasang di `.../Android/sdk/cmdline-tools/latest/`
2. Semua Android SDK licenses di-accept (`flutter doctor` → **No issues found!**)
3. JDK 17 (Temurin) dipasang untuk Gradle/AGP
4. `android/` di-generate via `flutter create --platforms=android --org id.monseeva`
5. Signing release: keystore `android/monseeva-release.jks` + `android/key.properties`
   (ter-ignore git), applicationId **`id.monseeva.app`**, min/target SDK mengikuti Flutter.

Perintah build:
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk (~56.5 MB)
```

**Verifikasi APK:** `apksigner verify --print-certs` → V2 signer `CN=Monseeva`;
`aapt dump badging` → `package: id.monseeva.app`, `versionName 1.1.0`, `label Monseeva`.

> Catatan: `android/key.properties` dan `*.jks` **tidak** di-commit (sudah di `.gitignore`).
> Simpan password keystore di tempat aman — hilang = tidak bisa update app di Play Store.

---

## Phase 5 — Fitur Lanjutan (SEBAGIAN SELESAI)

### Budget per Kategori (SELESAI)
- `lib/data/database/app_database.dart` — tabel `Budgets` (limit per kategori per bulan, unique `categoryId+year+month`)
- `lib/data/repositories/budget_repository.dart` — `setBudget` (upsert / hapus jika ≤0), `byMonth`, `watchAll`, `findByCategory`, `removeBudget`
- `lib/core/summary_providers.dart` — `BudgetStatus` (spent/limit/ratio/percent) + `budgetStatusProvider`
- `lib/core/widgets/budget_progress_card.dart` — progress bar warna dinamis (hijau <80%, oranye 80-100%, merah >100%)
- `lib/features/budget/budget_screen.dart` — layar Budget + toggle bulan + ringkasan total
- `lib/features/budget/set_budget_sheet.dart` — modal set/ubah/hapus budget (keypad + preset)
- Tab "Budget" ditambahkan di `app_home_shell.dart`; preview web di `main_web.dart` ikut di-override

**Verifikasi:** `test/repository_test.dart` +4 tes budget, `test/widget_smoke_test.dart` +2 tes budget → **lulus**.

### Insight Otomatis (SELESAI)
- `lib/core/insight_engine.dart` — `InsightEngine.generate()` (tone positif/warning/danger) atas ringkasan bulan, budget, dan transaksi
- `insightsProvider` di `lib/core/summary_providers.dart`
- `lib/core/widgets/insight_card.dart` — kartu insight di dashboard
- **Verifikasi:** `test/insight_engine_test.dart` — 6 tes lulus

### Target Menabung / Goals (SELESAI)
- Tabel `Goals` + **`schemaVersion 2`** + migrasi aditif `onUpgrade` (`from < 2` → `createTable(goals)`)
- `lib/data/repositories/goal_repository.dart` — `watchAll/all/create/update/addToSaved` (anti-negatif) / soft `delete`
- Model `Goal` + `lib/core/widgets/goal_card.dart`
- UI `lib/features/goals/goals_screen.dart` + `add_goal_sheet.dart`; **tab "Target"** di `app_home_shell.dart`
- **Verifikasi:** `test/repository_test.dart` (7 tes goal) + `test/migration_test.dart` (migrasi v1→v2) lulus

### Pengaturan & Dark Mode (SELESAI)
- `lib/data/repositories/settings_repository.dart` (get/set/watch + `clearAllData`)
- `lib/core/theme/theme_mode_provider.dart` + dark theme di `app_theme.dart`/`app_colors.dart`
- `lib/features/settings/settings_screen.dart` (RadioGroup tema, ekspor CSV, hapus semua data, tentang)
- Ikon gear di header dashboard sebagai pintu masuk Pengaturan

### Export CSV (SELESAI)
- `lib/core/utils/csv_exporter.dart` — header `Tanggal/Tipe/Kategori/Catatan/Nominal`, BOM UTF-8, escape, simpan ke `monseeva_exports/`
- **Verifikasi:** `test/csv_exporter_test.dart` — 7 tes lulus

### Masih NANTI
- Notifikasi pengingat harian (dependency titip sudah dihapus; tambah lagi bila perlu)
- Cloud sync (struktur data sudah siap: `syncStatus`, `updatedAt`, `deletedAt`)

---

## Phase 6 — P0 Kesiapan Jual (SELESAI)

Fokus: menutup celah yang menghalangi aplikasi dijual, sebelum fitur iklan.

- **Onboarding persisten** — key `onboarded`; onboarding hanya muncul sekali,
  restore backup juga tidak mengulang onboarding.
- **Kategori pemasukan** — default `Uang Saku 💰` (income); database lama yang
  belum punya kategori income otomatis mendapatkannya saat bootstrap.
- **Backup/restore JSON** — `backup_repository.dart` (validasi format & versi,
  ganti data dalam satu transaksi) + `backup_file_service.dart` (share sheet /
  file picker). Ekspor CSV kini dibagikan lewat share sheet, bukan folder privat.
- **Dark mode konsisten** — `theme_context.dart`; seluruh layar, bottom sheet,
  kartu, filter, dan keypad memakai token terang/gelap.
- **Filter riwayat** — bulan + kategori, state kosong dengan reset,
  pull-to-refresh, dan `allCategoriesProvider` agar nama kategori lama tetap
  tampil walau diarsipkan.
- **Test baru** — `backup_repository_test.dart`, `transaction_filter_test.dart`,
  `history_filter_test.dart`, `dark_mode_test.dart`,
  `settings_screen_test.dart`.
- **Verifikasi:** `flutter test` 64/64 lulus; `dart analyze` 0 error/0 warning/0 info.
- **Build:** `flutter build appbundle --release` sukses →
  `build/app/outputs/bundle/release/app-release.aab` (53,8 MB),
  `versionName 1.2.0`, `versionCode 3`, `targetSdk 36`.
- Versi naik ke **1.2.0+3**.

**Sisa untuk siap jual (belum):** pengingat harian, ikon/splash, tanggal
transaksi bisa diubah, UI kelola kategori custom, AdMob + premium bebas iklan,
kebijakan privasi, dan Play listing.

---

## Phase 7 — Backend Sync Supabase (FONDASI SELESAI, UJI E2E BELUM)

- **Skema lokal v4** — kolom `updatedAt`/`deletedAt`/`syncStatus` untuk
  kategori & budget; budget hapus menjadi soft delete; migrasi v1→v4 termasuk
  repair idempoten untuk database v3 dari build lain yang belum punya kolom
  sync (diverifikasi pada salinan database asli).
- **ID deterministik** — kategori default & budget memakai UUIDv5 agar dua
  perangkat tidak membuat duplikat; data lama dinormalisasi saat bootstrap.
- **Supabase** — `supabase/migrations/20261208000000_init.sql` (tabel + RLS +
  index), Edge Function `delete-account`, dan panduan `supabase/README.md`.
- **Auth** — login/daftar email-password lewat `AuthService`; layar
  Pengaturan → Akun & Sinkronisasi; logout & hapus akun.
- **Sync engine** — full sync dua arah (pull → merge LWW → push), tombstone,
  normalisasi kategori/budget, penanda `syncStatus`, dan proteksi akun berbeda.
- **Test** — `sync_service_test.dart` (6 skenario), `account_screen_test.dart`,
  migrasi v1→v3, ID deterministik, soft delete budget.
- **Privasi** — draft `PRIVACY.md`; perlu diisi kontak dan di-host.
- **Verifikasi:** `flutter test` 78/78 lulus; `dart analyze` 0 issue.
- **Build:** `flutter build appbundle --release` sukses →
  `build/app/outputs/bundle/release/app-release.aab` (56,7 MB),
  `versionName 1.3.0`, `versionCode 4`, `targetSdk 36`.

**Belum:** buat project Supabase nyata, jalankan SQL, deploy Edge Function,
uji dua perangkat dengan `--dart-define`, lalu finalisasi Data Safety Play.
Versi naik ke **1.3.0+4**.

---

## Phase 8 — Auth Flow Wajib (SELESAI, UJI DEVICE BELUM)

- **StartupGate** — onboarding → login wajib → Home; sesi Supabase langsung
  masuk Home; backend-off menampilkan layar error; debug bisa mode lokal lewat
  `ALLOW_LOCAL_MODE=true`.
- **Onboarding** — 3 halaman, tombol Lanjut pindah halaman, Mulai di halaman
  terakhir, tombol Lewati untuk langsung ke auth.
- **AuthGate** — `supabase_auth_ui`: Google (opsional via
  `GOOGLE_AUTH_ENABLED=true`) + email/password, konfirmasi password, lupa
  password, metadata nama panggilan, localization Indonesia.
- **Nama panggilan** — metadata `full_name` dipakai untuk sapaan dashboard.
- **Sync** — otomatis saat login/app dibuka, mismatch akun ditangani lewat
  layar reset data lokal.
- **Deep link Android** — `id.monseeva.app://login-callback`.
- **RLS test** — `supabase/tests/rls_test.sql` (pgTAP) untuk memastikan user
  tidak bisa melihat/mengubah data user lain. **Lokal: 7/7 PASS** lewat
  `supabase test db`.
- **Test:** `startup_gate_test.dart`, `onboarding_screen_test.dart`; total
  **81/81 lulus**, `dart analyze` 0 issue.
- **Versi:** 1.4.0+5.

**Belum:** setup Google OAuth di Google Cloud/Supabase, uji OAuth di Android
nyata, jalankan `supabase test db`, dan finalisasi email confirmation.

---

## Cara menjalankan test

```powershell
# Semua test
flutter test

# Per file
flutter test test/repository_test.dart
flutter test test/widget_smoke_test.dart
flutter test test/insight_engine_test.dart
flutter test test/csv_exporter_test.dart
flutter test test/migration_test.dart

# Analisa statis
dart analyze
```

---

## Catatan

- Rumus "Uang aman hari ini" saat ini: `sisa saldo bulan / sisa hari dalam bulan`
- Soft delete: data tidak benar-benar dihapus, hanya `deletedAt` diisi
- Web build **tidak didukung** (Drift pakai `dart:ffi`) — app ini native (Android/iOS/desktop)
