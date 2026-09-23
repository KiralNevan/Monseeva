# Monseeva — Status & Phases

Dokumen ini mencatat pembagian phase kerja dan status aktual (jujur, terverifikasi).

Terakhir diverifikasi: `flutter test` **14/14 lulus**, `dart analyze lib` **0 error / 0 warning** (11 info kosmetik `prefer_const_constructors`).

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

## Phase 4 — Build Android (PENDING, opsional)

Butuh di mesin ini:
1. Android cmdline-tools (belum ada)
2. `flutter doctor --android-licenses` (belum di-accept)

Setelah itu:
```bash
flutter build apk --debug
```

Alternatif jalan cepat tanpa Android:
- Aktifkan **Windows Developer Mode** → `flutter run -d windows`
- Install Android SDK cmdline-tools → `flutter run -d android`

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

### Masih NANTI
- Insight otomatis (kalimat bahasa Indonesia)
- Target menabung (goals)
- Notifikasi pengingat harian
- Export / backup CSV
- Cloud sync (struktur data sudah siap: `syncStatus`, `updatedAt`, `deletedAt`)

---

## Cara menjalankan test

```powershell
# Semua test
flutter test

# Hanya repository
flutter test test/repository_test.dart

# Hanya widget
flutter test test/widget_smoke_test.dart

# Analisa statis
dart analyze lib
```

---

## Catatan

- Rumus "Uang aman hari ini" saat ini: `sisa saldo bulan / sisa hari dalam bulan`
- Soft delete: data tidak benar-benar dihapus, hanya `deletedAt` diisi
- Web build **tidak didukung** (Drift pakai `dart:ffi`) — app ini native (Android/iOS/desktop)
