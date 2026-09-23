# Monseeva - Development Task List

## 📋 Overview

Task list ini mengatur semua pekerjaan development sesuai PRD dan spesifikasi desain. Prioritas adalah **MVP dulu** (fitur minimal), baru expand ke fitur lanjutan.

> **Lihat `STATUS.md` untuk status terverifikasi (jujur).**
> Kondisi saat ini: `flutter test` 14/14 lulus, `dart analyze` 0 error / 0 warning.

---

## 🗺️ Pembagian Phase

| Phase | Isi | Status |
|-------|-----|--------|
| Phase 1 | Design mockup HTML (`mockup/index.html`) | ✅ Selesai |
| Phase 2 | Theme & widget Flutter | ✅ Selesai |
| Phase 3 | Layar Flutter + data layer + tests | ✅ Selesai |
| Phase 4 | Build Android (cmdline-tools + license) | ⏸️ Pending |
| Phase 5 | Fitur lanjutan (budget ✅, insight, notif, goals, backup) | 🚧 Sebagian |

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

## ⏸️ Phase 4: Build Android (PENDING)

- [ ] Install Android cmdline-tools
- [ ] `flutter doctor --android-licenses`
- [ ] `flutter build apk --debug`
- [ ] Uji di device/emulator nyata
- Alternatif cepat: aktifkan Windows Developer Mode → `flutter run -d windows`

---

## 🚧 Phase 5: Fitur Lanjutan (SEBAGIAN SELESAI)

### Budget per Kategori ✅
- [x] Tabel `budgets` + `budget_repository.dart`
- [x] Widget progress bar (warna dinamis hijau/oranye/merah)
- [x] Modal set budget bulanan (`set_budget_sheet.dart`)
- [x] Warning 80% / danger 100%
- [x] Layar Budget + tab navigasi + toggle bulan
- [x] Ringkasan total terpakai vs total limit
- [x] Test: 4 repository + 2 widget → lulus

### Insight Otomatis
- [ ] Engine pola belanja (bandingkan minggu/bulan)
- [ ] Kalimat bahasa Indonesia yang ramah

### Target Menabung (Goals)
- [ ] Tabel `goals` + repository
- [ ] Kartu goal + progress
- [ ] Tambah dana cepat

### Notifikasi
- [ ] `flutter_local_notifications` (deps sudah ada)
- [ ] Pengingat harian customizable
- [ ] Pesan ramah

### Backup
- [ ] Export CSV
- [ ] Backup/restore file

### Cloud Sync (arsitektur sudah siap)
- [ ] Endpoint + auth
- [ ] Sinkronisasi pakai `syncStatus`/`updatedAt`/`deletedAt`

---

## 📝 Notes

- Web build tidak didukung (Drift pakai `dart:ffi`); app ini native.
- `prefer_const_constructors` info masih ada (kosmetik, non-blocking).
- Gunakan semantic commit: `feat:`, `fix:`, `chore:`, `docs:`.

