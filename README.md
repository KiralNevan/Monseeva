# Monseeva 💰

Aplikasi pencatat keuangan sederhana untuk mahasiswa yang baru belajar mengelola uang saku.

[![Flutter](https://img.shields.io/badge/Flutter-3.24+-blue.svg)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.5+-orange.svg)](https://dart.dev)

---

## 📱 About

**Monseeva** membantu mahasiswa membangun kesadaran finansial sejak dini dengan cara yang mudah, menyenangkan, dan tidak menghakimi. Aplikasi ini fokus pada **kemudahan penggunaan** - catat transaksi di bawah 5 detik!

### ✨ Key Features

- ✅ Catat transaksi < 5 detik (keypad cepat + preset nominal)
- ✅ Dashboard dengan "Uang aman per hari"
- ✅ **Insight otomatis** dalam bahasa Indonesia (pola belanja & peringatan)
- ✅ **Budget per kategori** dengan progress bar warna dinamis
- ✅ **Target menabung (Goals)** dengan progres
- ✅ Kategori default anak kos + kategori pemasukan **Uang Saku**
- ✅ Riwayat transaksi terfilter per bulan & kategori
- ✅ **Dark mode** + layar Pengaturan
- ✅ **Backup/restore data penuh (JSON)** + ekspor CSV yang bisa dibagikan
- ✅ Onboarding 3 halaman + login wajib (Google/email)
- ✅ **Sync otomatis antar perangkat** (Supabase)
- ✅ Offline-first setelah login pertama; data lokal + cloud
- ✅ Login wajib — akun dipakai untuk backup & pemulihan
- ✅ Bahasa Indonesia friendly

---

## 🎯 Target User

- Mahasiswa S1 yang belum punya kebiasaan mencatat pengeluaran
- Uang saku rutin dari orang tua/kiriman
- Membutuhkan reminder sederhana dan insight tanpa jargon rumit

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK >= 3.44.0
- Dart SDK >= 3.12.0
- **JDK 17** (untuk build Android; JDK 25 belum didukung Android Gradle Plugin)
- Android SDK + cmdline-tools (untuk build Android)
- Android Studio / VS Code with Flutter extension
- Emulator atau device Android/iOS

### Installation

```bash
# Clone repository (jika sudah ada)
cd Monseeva

# Install dependencies
flutter pub get

# Run on connected device/emulator
flutter run
```

### Sync opsional (Supabase)

Tanpa konfigurasi ini aplikasi tetap berjalan penuh secara lokal. Untuk
mengaktifkan akun & sync, ikuti [`supabase/README.md`](./supabase/README.md),
lalu jalankan:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=xxxx \
  --dart-define=GOOGLE_AUTH_ENABLED=true
```

`GOOGLE_AUTH_ENABLED` opsional; kalau false, tombol Google disembunyikan dan
email/password tetap dipakai. Setup provider Google ada di
[`supabase/README.md`](./supabase/README.md).

Detail arsitektur ada di [`BACKEND-SYNC.md`](./BACKEND-SYNC.md).

### Build APK (Android)

Build release butuh keystore. Buat `android/key.properties` (tidak di-commit):

```properties
storePassword=<password>
keyPassword=<password>
keyAlias=monseeva
storeFile=monseeva-release.jks
```

Letakkan file `.jks` di `android/`, lalu:

```bash
flutter build apk --release
```

Output akan tersedia di:
```
build/app/outputs/flutter-apk/app-release.apk
```

Package: `id.monseeva.app` · label: **Monseeva**

---

## 📂 Project Structure

```
monseeva/
├── lib/
│   ├── core/
│   │   ├── backend/            # Supabase auth + sync engine
│   │   ├── localization/       # Terjemahan widget auth
│   │   ├── theme/              # App colors, typography, spacing
│   │   ├── widgets/            # Reusable UI components
│   │   ├── utils/              # Formatters & helpers
│   │   └── constants/          # App-wide constants
│   ├── data/
│   │   ├── database/           # Drift SQLite database
│   │   │   ├── app_database.dart
│   │   │   └── schema/         # Table definitions
│   │   └── repositories/       # Data access layer
│   └── main.dart               # Entry point
├── supabase/                   # SQL migration + Edge Function + RLS test
├── assets/                     # Fonts, images (future)
├── prd.md                      # Product Requirements Document
├── design.md                   # Design specification
└── todo.md                     # Development task list
```

---

## 🛠 Tech Stack

| Category | Technology |
|----------|------------|
| Framework | Flutter 3.44+ |
| State Management | Riverpod 2.6 |
| Database | Drift (SQLite) |
| Sync (opsional) | Supabase (Postgres + Auth) |
| Charts | fl_chart |
| Localization | intl (id_ID) |

---

## 📋 Roadmap

### Phase 1 - MVP (Week 1-2) ✅ Done
- [x] Project setup & folder structure
- [x] Theme system (colors, typography)
- [x] Database layer (Drift tables + seed)
- [x] Core widgets (MetricCard, HeroBalanceCard, DonutBreakdown)
- [x] Dashboard screen (UI only, no real data yet)
- [x] Transaction input bottom sheet
- [x] History screen

### Phase 2 - Integration (Week 3-4) ✅ Done
- [x] Connect UI ↔ Database
- [x] CRUD transactions fully functional
- [x] Monthly statistics & trends
- [x] Edit/Delete transactions
- [x] Polish & UX improvements

### Phase 3 - Beta Testing (Week 5)
- [ ] Internal testing with 10-20 beta users
- [ ] Collect feedback
- [ ] Bug fixes based on feedback

### Phase 4 - V1.1 Release ✅ Done
- [x] Budget per kategori
- [x] Smart insights (kalimat bahasa Indonesia)
- [x] Target menabung (goals)
- [x] Export CSV backup
- [x] Backup/restore data penuh (JSON)
- [x] Layar Pengaturan + dark mode
- [x] Build APK release (signed)
- [ ] Pengingat harian (notifikasi)

### Phase 5 - Backend Sync (V1.3) ✅ Done
- [x] Skema lokal v3 + ID deterministik untuk sync
- [x] SQL Supabase + RLS + Edge Function hapus akun
- [x] Login email/password + layar Akun
- [x] Sync engine dua arah + test fake API
- [x] Migrasi repair v4 untuk database lama
- [ ] Buat project Supabase & uji dua perangkat
- [ ] Privacy policy + Play Data Safety final

### Phase 6 - Auth Flow (V1.4) 🚧 In progress
- [x] Onboarding 3 halaman dengan tombol per halaman
- [x] Login wajib: Google + email (supabase_auth_ui)
- [x] StartupGate: onboarding → auth → home
- [x] Nama panggilan di sapaan dashboard
- [x] RLS test SQL (pgTAP)
- [ ] Uji Google OAuth di device nyata
- [ ] Uji sync dua perangkat

---

## 🎨 Design System

Aplikasi mengadopsi gaya modern SaaS dengan penyesuaian untuk audiens muda:

- **Base Color:** Biru santai (#4C6FFF)
- **Gradient Accents:** Hijau → Pink → Ungu
- **Typography:** Plus Jakarta Sans (modern, readable)
- **Cards:** Rounded corners, soft shadows
- **Numbers:** Large, bold for emphasis

See [`design.md`](./design.md) untuk spesifikasi lengkap.

---

## 📖 Documentation

| File | Description |
|------|-------------|
| [`prd.md`](./prd.md) | Product Requirements Document - fitur & user stories |
| [`design.md`](./design.md) | Design specification - warna, tipografi, komponen |
| [`todo.md`](./todo.md) | Development task list - progress tracking |
| [`BACKEND-SYNC.md`](./BACKEND-SYNC.md) | Desain sync Supabase, RLS, dan fase implementasi |
| [`PRIVACY.md`](./PRIVACY.md) | Draft kebijakan privasi (isi kontak sebelum publish) |
| [`RENCANA-KOMERSIAL.md`](./RENCANA-KOMERSIAL.md) | Rencana komersialisasi (iklan + premium no-ads) |

---

## 👤 Author

**Kiral** - Initial work

---

## 📝 License

This project is created for educational and portfolio purposes.

---

## 🙏 Acknowledgments

- Font: [Plus Jakarta Sans](https://fonts.google.com/specimen/Plus+Jakarta+Sans) by Ryoichi Tsukimoto
- Inspiration: Upstream SaaS mobile app design
- Community: Flutter Indonesia Discord

---

**Built with ❤️ for Indonesian students**
