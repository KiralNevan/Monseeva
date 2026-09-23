# AGENTS.md — Monseeva

Panduan untuk AI coding agent (dan kontributor baru) yang bekerja di repo ini.
Baca ini **sebelum** mengubah kode.

---

## 1. Apa proyek ini

**Monseeva** — aplikasi pencatat keuangan untuk mahasiswa Indonesia. Offline-first,
tanpa login, fokus mencatat transaksi < 5 detik, dashboard "uang aman hari ini",
kategori default anak kos, riwayat grouping per tanggal.

- Tech: **Flutter 3.44 · Dart 3.12 · Riverpod 2.6 · Drift (SQLite) · fl_chart**
- Bahasa UI: **Bahasa Indonesia** (ramah, tidak menghakimi)
- Arsitektur: **feature-first** + repository pattern (lihat §3)

Sumber kebenaran produk & desain (jangan duplikasi, rujuk saja):

| File | Isi |
|------|-----|
| `prd.md` | Requirement, user story, acceptance criteria, roadmap |
| `design.md` | Color, typography, spacing, spesifikasi komponen, layout layar |
| `todo.md` | Task list per phase |
| `STATUS.md` | Status **terverifikasi & jujur** per phase |
| `README.md` | Ringkasan publik + cara install |

> Jika ada konflik, `STATUS.md` adalah sumber status aktual; `prd.md`/`design.md`
> adalah sumber niat desain.

---

## 2. Perintah penting

Jalankan dari root repo `C:\Users\Kiral\Monseeva`.

```powershell
flutter pub get                 # install dependencies

flutter test                    # semua test (saat ini 40 lulus)
flutter test test/repository_test.dart
flutter test test/widget_smoke_test.dart

dart analyze                    # analisa statis (target: 0 error / 0 warning)

# Regenerasi kode Drift setelah mengubah tabel di app_database.dart:
dart run build_runner build --delete-conflicting-outputs

# Jalankan app
flutter run                     # device/emulator native
flutter run -d windows          # butuh Windows Developer Mode
flutter run -d chrome -t lib/main_web.dart   # preview UI (data dummy, read-only)

# Build APK release (butuh JDK 17 + Android SDK; signing di android/key.properties)
flutter build apk --release
```

**Definisi "selesai" untuk tiap perubahan:** `flutter test` lulus **dan**
`dart analyze` bersih (0 error/0 warning). Info kosmetik
`prefer_const_constructors` yang sudah ada boleh dibiarkan, tapi jangan
menambah yang baru bila mudah dihindari.

---

## 3. Struktur & arsitektur

```
lib/
├── main.dart                       # entry FLUTTER NATIVE (pakai database asli)
├── main_web.dart                   # entry PREVIEW WEB (data dummy, tanpa DB)
├── core/
│   ├── constants/app_constants.dart
│   ├── theme/                      # app_colors, app_typography, app_spacing, app_theme,
│   │                               #   theme_mode_provider (tema terang/gelap/sistem)
│   ├── widgets/                    # komponen reusable (metric_card, hero_balance_card,
│   │                               #   donut_breakdown, pill_toggle, category_avatar,
│   │                               #   transaction_card, budget_progress_card,
│   │                               #   insight_card, goal_card)
│   ├── providers.dart              # provider database + repository + stream data
│   ├── summary_providers.dart      # ringkasan bulan (MonthSummary), BudgetStatus, insights
│   ├── insight_engine.dart         # mesin insight otomatis (bahasa Indonesia)
│   └── utils/rupiah_formatter.dart, csv_exporter.dart
├── data/
│   ├── models.dart                 # model UI murni (Category, Transaction, Goal, Budget)
│   ├── database/app_database.dart  # tabel Drift (+ schemaVersion 2) + generasi .g.dart
│   └── repositories/               # transaction, category, budget, goal, settings
└── features/
    ├── onboarding/                 # seed kategori default saat "Mulai"
    ├── home/app_home_shell.dart    # bottom nav (Beranda/Budget/Target/Riwayat) + FAB
    ├── dashboard/                  # hero, metrik, donut, toggle bulan, insight, gear settings
    ├── history/                    # grouping tanggal, swipe delete, tap edit
    ├── budget/                     # layar budget + set_budget_sheet
    ├── goals/                      # goals_screen + add_goal_sheet
    ├── settings/                   # settings_screen (tema, CSV, hapus data, tentang)
    └── transactions/input_sheet.dart  # bottom sheet input cepat

test/
├── repository_test.dart            # transaksi/budget/goal/settings repo
├── widget_smoke_test.dart          # render dashboard/riwayat/budget + regresi
├── insight_engine_test.dart        # logika insight
├── csv_exporter_test.dart          # format & escape CSV
└── migration_test.dart             # migrasi DB v1 -> v2 (createTable goals)
```

### Aturan lapisan (penting)

1. **Repository** adalah satu-satunya pintu akses data. UI **tidak boleh** memanggil
   Drift langsung — selalu lewat repository.
2. **`data/models.dart`** adalah model murni untuk UI (tanpa `dart:ffi`/Drift) supaya
   UI bisa jalan di web preview. Konversi baris Drift (`CategoryRow`/`TransactionRow`)
   → model dilakukan oleh mapper di `core/providers.dart`.
3. **Widget** menerima data lewat constructor; ambil data lewat Riverpod provider di
   `core/providers.dart` / `core/summary_providers.dart`.
4. **Theme** wajib konsisten: pakai token dari `core/theme/`, jangan hardcode warna/ukuran.
5. **Soft delete**: transaksi dihapus dengan mengisi `deletedAt` (dan `syncStatus`
   = `pendingDelete`) — row tidak benar-benar dihapus. Query baca selalu filter
   `deletedAt IS NULL`.

---

## 4. Konvensi kode

- Gaya: mengikuti `analysis_options.yaml` (`flutter_lints`) + `prefer_const_constructors`,
  `require_trailing_commas`, `use_key_in_widget_constructors`. File `*.g.dart` di-exclude.
- **Trailing comma wajib** (linter aktif) dan tipe eksplisit di lokal variabel umum
  dipakai di kode ini (`final String id`, `final List<CategoryRow> rows`).
- Penamaan: file `snake_case.dart`, kelas `PascalCase`, konstanta `camelCase`.
- Komentar & string UI: **Bahasa Indonesia**. Komentar menjelaskan *kenapa*, bukan *apa*.
- Tipe transaksi/kategori selalu string literal `'income'` / `'expense'`
  (lihat `AppConstants.typeIncome` / `typeExpense`). `syncStatus`: `'local'` |
  `'synced'` | `'pendingDelete'`.
- Nilai format Rupiah lewat `core/utils/rupiah_formatter.dart` (jangan format manual).
- Commit: conventional commits — `feat:`, `fix:`, `chore:`, `docs:`.

---

## 5. Aturan tema & desain (ringkas dari `design.md`)

- Palet: primary `#4C6FFF`, background `#F5F7FB`, surface `#FFFFFF`,
  textPrimary `#16181D`, textSecondary `#8A90A2`, border `#ECEEF4`.
- Gradient hero/donut: hijau `#3FB984` → ungu `#9B6DFF` (aksen pink `#F0679E` di tengah).
- Semantik: income `#3FB984`, expense `#F0679E`, warning `#F59E0B`, danger `#EF4444`.
- Font: **Plus Jakarta Sans** (bundled `assets/fonts/`).
- Angka hero besar & tebal (min 40sp bold), kartu rounded 20px, pill toggle full-round.

---

## 6. Platform & gotchas (JANGAN diabaikan)

- **Web build tidak didukung** untuk app asli: Drift memakai `dart:ffi`. Untuk
  preview web gunakan `-t lib/main_web.dart` (provider di-override dengan data dummy,
  read-only).
- **Path database**: memakai `getApplicationSupportDirectory()` (`AppData/Roaming/<app>`),
  **bukan** Documents — Documents bisa di OneDrive dan bikin SQLite gagal buka
  (`SqliteException code 14`). Jangan ubah ke Documents.
- **`dart analyze` (whole project)** yang jadi target bersih. Folder `build/` berisi
  `sqlite3-src` pihak ketiga — jangan sentuh / jangan dianalisa.
- **Jangan commit artefak build**: `build/`, `.dart_tool/`, `*.g.dart`,
  `.flutter-plugins-dependencies` sudah di-gitignore.
- **Android signing**: `android/key.properties` + `android/*.jks` **tidak** di-commit
  (sudah di-gitignore). Jangan pernah menaruh password keystore di file yang di-commit.
  Build release butuh **JDK 17** (JDK 25 belum didukung AGP versi ini).
- **Migrasi DB**: setiap mengubah skema, naikkan `schemaVersion` **dan** tambah langkah
  di `onUpgrade` (aditif, jangan `dropAll`). Lihat pola v1→v2 (createTable goals) &
  `test/migration_test.dart`.
- Saat mengubah tabel Drift → **wajib** jalankan `build_runner` dan ikut sertakan
  perubahan `app_database.g.dart` yang relevan bila diperlukan.
- **Regresi yang pernah terjadi**: `int.clamp(0, balance)` crash saat `balance`
  negatif (pengeluaran tanpa pemasukan). Sudah diperbaiki di
  `core/summary_providers.dart` dan dijaga `widget_smoke_test.dart`. Jaga perilaku ini.
- Aset: folder `assets/raw/` sengaja **tidak** didaftarkan di `pubspec.yaml`
  (hanya untuk master), sedangkan `assets/monseeva_logo.png` di-bundle.
  Optimasi aset lewat `python tool/optimize_assets.py`.

---

## 7. Alur kerja yang disarankan

1. Cek `STATUS.md` & `todo.md` untuk tahu apa yang sudah/belum dikerjakan.
2. Untuk perubahan desain, sesuaikan dulu `design.md` (atau `mockup/index.html`),
   baru implement ke Flutter.
3. Implementasi mengikuti §3 (repository → provider → widget).
4. Tambah/perbarui test bila menyentuh logika data atau perilaku UI.
5. Verifikasi: `flutter test` + `dart analyze lib`.
6. Perbarui `STATUS.md` / `todo.md` bila phase atau status berubah.

---

## 8. Kontak/legenda cepat

- Engine "Uang aman hari ini": `sisa saldo bulan / sisa hari dalam bulan`
  (lihat `core/summary_providers.dart`). Jika saldo ≤ 0 → tampil `Rp 0`.
- Kategori default: 9 kategori anak kos dari `CategoryRepository._defaults`
  (di-seed sekali saat tabel masih kosong).
