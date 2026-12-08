# Rencana Komersialisasi Monseeva (Model Iklan)

> Dokumen kerja untuk mengubah Monseeva dari proyek portfolio menjadi produk
> yang dijual di Google Play dengan **model iklan + premium bebas iklan**.
> Status: **draft untuk dibahas**, belum dieksekusi.
>
> Terakhir disusun: 8 Desember 2026.

---

## 1. Ringkasan eksekutif

| Item | Keputusan |
|---|---|
| Produk | Aplikasi catatan keuangan offline-first untuk mahasiswa Indonesia |
| Model bisnis | **Gratis didukung iklan** + **premium sekali bayar untuk menghilangkan iklan** |
| Fitur | **Semua fitur gratis.** Premium hanya menghapus iklan |
| Harga premium | **Rp 10.000** (early bird 30 hari) → **Rp 15.000** |
| Iklan | Google AdMob; banner di dashboard & riwayat; **tanpa iklan di alur input** |
| Platform awal | Android/Google Play |
| Target rilis | **6–8 minggu** paruh waktu, **4–6 minggu** intens |
| Biaya wajib | Play Console US$25 + domain/halaman privasi ± Rp 200.000 |
| Target 90 hari | 3.000–10.000 install, rating ≥ 4,3, premium 1–3%, iklan aktif |
| Prinsip | Data keuangan tetap di HP; iklan transparan; tidak ada iklan yang mengganggu pencatatan |

**Pentingnya jujur soal model ini:**

- Iklan hanya menghasilkan uang jika **jumlah pengguna aktif besar**. Dengan
  3.000 install, pendapatan iklan realistis hanya ratusan ribu rupiah per bulan.
- Premium "bebas iklan" adalah pembelian impulsif; konversinya biasanya
  **1–3%**. Ini bukan sumber pendapatan utama pada skala kecil.
- Iklan membutuhkan internet dan **ID perangkat** dari Google. Klaim
  "tanpa tracking" harus dihapus dan diganti dengan penjelasan yang jujur:
  data keuangan tidak pernah dikirim ke server Monseeva, tetapi Google AdMob
  memproses data perangkat untuk iklan.
- Iklan di aplikasi keuangan harus hati-hati: jangan sampai muncul iklan
  pinjol, crypto, judi, atau "cepat kaya". Blokir kategori tersebut di AdMob.

Karena itu, prioritasnya adalah **pertumbuhan pengguna organik** (kampus,
TikTok/Instagram, komunitas), bukan membeli iklan untuk mendapatkan install.
Biaya akuisisi berbayar hampir pasti lebih besar daripada pendapatan per user.

---

## 2. Asumsi dan keputusan yang harus diambil lebih dulu

Centang setelah diputuskan:

- [ ] **Jual ke pengguna** (Play Store) atau **jual source code/template**?
      Rekomendasi: Play Store. Alternatif source code ada di §13.
- [ ] Akun Play Console: **personal** atau **organisasi**?
      Personal baru (dibuat setelah 13 Nov 2023) wajib closed test 12 tester
      selama 14 hari. Organisasi bebas dari aturan itu, tetapi butuh D-U-N-S.
- [ ] Akun **AdMob** dan profil pembayaran (butuh data pajak & rekening).
- [ ] Format iklan v1: **banner saja** (rekomendasi) atau banner + native.
      Interstitial **tidak** dipakai di v1 karena merusak alur < 5 detik.
- [ ] Iklan **non-personalized** (rekomendasi awal) atau personalized dengan
      consent UMP? Non-personalized lebih ramah privasi, eCPM lebih rendah.
- [ ] Harga premium: **Rp 10.000** early bird → **Rp 15.000**.
- [ ] Apakah v1 tetap **tanpa cloud sync**? Rekomendasi: ya.
- [ ] Siapa pemilik akun Play/AdMob dan email support?
- [ ] Nama "Monseeva" sudah dicek di Play Store dan sebagai domain/merek?

> **Aturan Play Store 2026 yang mengikat:**
> - Target API **Android 16 (API 36)** untuk aplikasi/update baru sejak
>   31 Agustus 2026. Verifikasi `targetSdk` di project Flutter 3.44.
> - Unggah **AAB**, bukan APK.
> - Akun personal baru: **12 tester, 14 hari berturut-turut**, tester harus
>   benar-benar memakai aplikasi. Berlaku per aplikasi.
> - Verifikasi developer Android berlaku di **Indonesia sejak 30 September
>   2026**. Untuk aplikasi yang hanya di Play Store, umumnya otomatis;
>   cek status registrasi paket di Play Console.
> - Aplikasi dengan iklan wajib mengisi deklarasi **Ads** dan **Data Safety**.
> - Monseeva adalah **pencatat pribadi**, bukan penyedia jasa keuangan.
>   Tulis disclaimer dan jangan tampilkan iklan produk keuangan berisiko.

---

## 3. Audit kesiapan jual (kondisi repo saat ini)

| # | Area | Kondisi | Dampak | Prioritas |
|---|---|---|---|---|
| 1 | Onboarding | Muncul **setiap kali app dibuka**; key `onboarded` tidak dipakai | Terlihat belum jadi, mengganggu retensi | **P0** |
| 2 | Pemasukan | Semua kategori default `expense`; tab Pemasukan kosong | **Pemasukan tidak bisa dicatat** | **P0** |
| 3 | Riwayat | Filter bulan/kategori belum ada, padahal README mengklaim ada | Klaim tidak jujur, UX kurang | **P0** |
| 4 | Backup | CSV disimpan di folder privat aplikasi | Fitur ekspor praktis tidak berguna | **P0** |
| 5 | Restore | Belum ada impor data penuh | User takut kehilangan data | **P0** |
| 6 | Dark mode | Hanya sebagian layar | Kualitas visual rendah | **P0** |
| 7 | Ikon & splash | Masih ikon default Flutter | Tidak profesional di toko | **P0** |
| 8 | Privasi & ketentuan | Belum ada; klaim "tanpa tracking" | **Tidak bisa publish dengan iklan** | **P0** |
| 9 | SDK iklan | Belum ada AdMob/internet permission | Tidak ada pendapatan iklan | **P0** |
| 10 | Premium bebas iklan | Belum ada billing/entitlement | Tidak ada opsi upgrade | **P0** |
| 11 | Consent & data safety | Belum ada deklarasi iklan | Risiko penolakan Play | **P0** |
| 12 | Tanggal transaksi | Selalu `DateTime.now()` | Catatan susulan tidak akurat | **P1** |
| 13 | Pengingat harian | Belum ada | Retensi harian lemah | **P1** |
| 14 | Kelola kategori | Repo siap, UI belum ada | User tidak bisa menyesuaikan | **P1** |
| 15 | Crash/ANR | Belum ada pelaporan sendiri | Beta buta terhadap crash | **P1** |
| 16 | Performa data | Memuat semua transaksi; belum ada index | Lambat setelah ribuan transaksi | **P1** |
| 17 | Test | 40 test; belum ada integration test | Risiko regresi saat rilis | **P1** |
| 18 | CI/CD | Belum ada GitHub Actions | Build rilis manual rawan | **P2** |
| 19 | Ukuran aplikasi | ± 56 MB; SDK iklan menambah | Unduhan lebih berat | **P2** |
| 20 | Aksesibilitas | Belum diuji TalkBack/font 200% | Sebagian user terhambat | **P2** |

**Kesimpulan:** ada **11 blocker P0** sebelum aplikasi layak dijual dengan
iklan. Tiga yang paling mendesak: onboarding berulang, pemasukan tidak bisa
dicatat, dan belum ada fondasi iklan/privasi sama sekali.

---

## 4. Model bisnis: iklan + premium bebas iklan

### Perbandingan opsi

| Model | Kelebihan | Kekurangan | Keputusan |
|---|---|---|---|
| **Iklan + no-ads IAP** | Semua fitur gratis; pendapatan dari volume; upgrade sederhana | Butuh DAU besar; privasi; risiko UX | **Dipilih** |
| Freemium fitur | Bisa monetisasi fitur | Mengunci fitur; kompleks | Tidak |
| Berbayar di muka | Sederhana | Menghalangi unduhan | Tidak |
| Langganan | Pendapatan berulang | Butuh cloud/backend; churn | Tidak |
| Donasi | Ramah | Tidak andal | Tidak |

### Aturan penempatan iklan (wajib)

- **Tidak ada iklan** di: onboarding, bottom sheet input, halaman pengaturan,
  form budget/target, dialog konfirmasi, atau saat keyboard terbuka.
- Banner hanya di bagian bawah **dashboard** dan **riwayat**, di dalam
  scroll — bukan menutupi FAB/navigasi.
- Jarak aman dari tombol: minimal 16 dp; jangan menempel ke tombol "Simpan".
- Tidak ada interstitial saat menyimpan transaksi. Kalau nanti dicoba,
  frekuensi maksimal 1× per sesi dan tidak pernah setelah transaksi pertama.
- Native ad (jika dipakai) diberi label **"Iklan"** dan tidak menyamar
  sebagai transaksi.
- Saat offline, premium, atau iklan gagal dimuat: **collapse** ruang iklan,
  jangan tampilkan kotak kosong/error.
- Blokir kategori iklan berisiko: pinjaman online, crypto/investasi,
  judi, "cepat kaya", alkohol, dating.

### Pembagian fitur

**Gratis (semua fitur):**
- Catat pemasukan/pengeluaran, kategori, catatan
- Dashboard, donut, insight
- Budget, target tabungan
- Riwayat + filter
- Ekspor CSV, backup/restore
- Pengingat harian, dark mode
- **Didukung iklan**

**Premium (sekali bayar):**
- **Menghilangkan semua iklan.**
- Tidak ada fitur lain yang dikunci. Ini penting untuk kepercayaan dan
  menghindari kesan "pay-to-win" pada aplikasi keuangan.

Harga: **Rp 10.000** early bird 30 hari → **Rp 15.000** normal.

---

## 5. Rencana fase

Estimasi untuk **solo developer, 2–3 jam/hari**. Kalau intens, kalikan 0,6.

### Fase 0 — Keputusan & administrasi (2–3 hari)

- [ ] Putuskan harga premium & format iklan.
- [ ] Daftar/verifikasi Play Console (US$25). **Lakukan sekarang** karena
      verifikasi identitas bisa 1–2 hari kerja.
- [ ] Daftar **AdMob**, lengkapi profil pembayaran/pajak, buat app + ad unit
      banner (test unit dipakai saat development).
- [ ] Tentukan akun personal vs organisasi; siapkan rencana 12 tester.
- [ ] Rekrut 15–20 calon tester dari kampus/komunitas.
- [ ] Cek nama "Monseeva" di Play Store & domain.
- [ ] Buat email support.
- [ ] Putuskan personalized vs non-personalized ads (rekomendasi:
      non-personalized dulu).

**Output:** akun Play + AdMob aktif, daftar tester, keputusan model.

---

### Fase 1 — Product hardening P0 (7–10 hari)

Detail teknis di §7.

1. **Onboarding persisten** — tampil sekali, bisa diubah dari Pengaturan.
2. **Pemasukan bisa dicatat** — seed kategori `Uang Saku` (income) + test.
3. **Backup/restore penuh + CSV bisa dibagikan** — share sheet/file picker.
4. **Dark mode konsisten** — audit semua layar & widget.
5. **Filter riwayat** — bulan + kategori + pull-to-refresh.
6. **Ikon aplikasi & splash** — logo Monseeva.
7. **Tanggal transaksi bisa diubah** saat input.
8. **Perbaikan kecil**: versi 1.2.0, 14 info linter, sinkronkan dokumen.

**Gate:** `flutter test` lulus, `dart analyze` bersih, build AAB release sukses,
uji manual di 1 HP fisik + 1 emulator.

---

### Fase 2 — Iklan, premium, & legal (5–7 hari)

- [ ] Integrasi `google_mobile_ads` + AdMob app ID + banner test.
- [ ] Banner di dashboard & riwayat; collapse saat offline/gagal.
- [ ] `AdService`/`AdBanner` dengan platform guard (Android/iOS saja).
- [ ] Filter kategori iklan berisiko di AdMob.
- [ ] Implementasi Play Billing untuk **premium bebas iklan**:
      produk `monseeva_no_ads`, sekali bayar, restore.
- [ ] Tombol "Hilangkan iklan" di Pengaturan + layar penjelasan singkat.
- [ ] Uji pembelian memakai **license testing** (tester tidak ditagih).
- [ ] Tulis **Kebijakan Privasi** (termasuk AdMob & ID perangkat) dan
      **Ketentuan Layanan**.
- [ ] Publikasikan halaman privasi di GitHub Pages/domain.
- [ ] Lengkapi **Data Safety** & deklarasi **Ads** di Play Console.
- [ ] Update copy onboarding: data keuangan lokal, iklan oleh Google.
- [ ] Disclaimer: bukan lembaga keuangan, bukan nasihat investasi.

**Gate:** banner tampil di build release test, hilang setelah pembelian,
restore berhasil, halaman privasi publik, tidak ada iklan di alur input.

---

### Fase 3 — Aset & listing Play Store (3–5 hari)

- [ ] Ikon 512×512, adaptive icon, feature graphic 1024×500.
- [ ] 6–8 screenshot: onboarding, dashboard, input cepat, budget, target,
      riwayat + filter, dark mode, layar "Hilangkan iklan".
- [ ] Screenshot tablet 7" dan 10".
- [ ] Video 30 detik (opsional).
- [ ] Judul ≤ 30 karakter, deskripsi singkat ≤ 80, deskripsi penuh ≤ 4000.
- [ ] Kategori: Finance. Tag: personal finance, budgeting, student.
- [ ] Content rating (IARC), target audience 18+.
- [ ] Deklarasi **iklan: ya**; Data Safety: ID perangkat untuk iklan.
- [ ] Kebijakan privasi URL + email support.
- [ ] Copy listing yang jujur: gratis, didukung iklan, bisa dihilangkan
      sekali bayar (lihat §10).

**Gate:** semua field Play Console terisi, tidak ada warning merah.

---

### Fase 4 — Closed beta 12–25 tester, 14 hari (2–3 minggu)

- [ ] Unggah AAB ke track **Closed testing**.
- [ ] Tambahkan 15–20 tester lewat email/Google Group.
- [ ] Pastikan tester **opt-in** dan tetap opt-in 14 hari berturut-turut.
- [ ] Minta tester memakai: catat ≥ 5 transaksi, atur budget, buat target,
      coba backup/restore, lihat iklan, coba beli premium (license test),
      pastikan iklan hilang setelah pembelian.
- [ ] Kumpulkan feedback lewat Google Form singkat.
- [ ] Pantau Play Vitals: crash, ANR, startup.
- [ ] Perbaiki blocker; rilis update ke track yang sama.
- [ ] Kumpulkan 3–5 testimoni.

**Gate:** 0 crash fatal di minggu terakhir, rating internal ≥ 4/5,
12+ tester terpenuhi 14 hari, iklan & pembelian terbukti.

---

### Fase 5 — Launch produksi (3–5 hari)

- [ ] Ajukan akses produksi, jawab kuesioner testing.
- [ ] Staged rollout **10% → 50% → 100%** selama 3–7 hari.
- [ ] Pantau crash-free rate, retensi awal, rating, ulasan, pendapatan iklan.
- [ ] Balas semua ulasan di minggu pertama.
- [ ] Siapkan proses hotfix.
- [ ] Umumkan ke komunitas kampus, Instagram/TikTok, grup mahasiswa.

**Gate:** aplikasi live, iklan terisi, pembelian premium pertama masuk,
tidak ada lonjakan crash.

---

### Fase 6 — Growth 30/60/90 hari

**30 hari:**
- [ ] Kumpulkan 20+ ulasan; minta review in-app setelah 7 hari pemakaian.
- [ ] Analisis funnel: install → onboarding → transaksi pertama → transaksi
      ke-5.
- [ ] Uji penempatan iklan: dashboard vs riwayat; jangan menambah frekuensi
      jika rating turun.
- [ ] Uji harga premium: Rp 10.000 vs Rp 15.000.
- [ ] Konten TikTok/Reels: "uang saku cepat habis", "cara atur uang kos".

**60 hari:**
- [ ] Rilis fitur retensi (widget catat cepat, pengingat lebih pintar).
- [ ] Kerja sama komunitas kampus/HIMA/BEM.
- [ ] Promo code premium untuk mahasiswa.

**90 hari:**
- [ ] Evaluasi: DAU, retensi, eCPM, konversi premium.
- [ ] Jika pendapatan iklan terlalu kecil, pertimbangkan:
      native ad, tawaran kampus, atau fitur Pro opsional (tanpa mengunci
      fitur inti).
- [ ] Roadmap v1.3 berdasarkan feedback.
- [ ] Pertimbangkan iOS (butuh Mac + Apple Developer US$99/tahun).

---

## 6. Play Store compliance checklist 2026

| Syarat | Status | Aksi |
|---|---|---|
| Target API 36 | Perlu verifikasi | Cek `targetSdk`; Flutter 3.44 biasanya 36 |
| AAB, bukan APK | Perlu | `flutter build appbundle --release` |
| Play App Signing | Perlu | Enroll saat upload pertama; backup keystore |
| Akun personal: 12 tester/14 hari | Perlu (jika akun baru) | Fase 4 |
| Verifikasi developer (Indonesia) | Perlu | Cek registrasi paket di Play Console |
| Kebijakan privasi publik | Belum | Fase 2; sebut AdMob |
| Data Safety | Belum | Deklarasikan ID perangkat untuk iklan |
| Deklarasi iklan | Belum | **Ya** — ada iklan |
| Content rating | Belum | IARC; target 18+ |
| Izin `INTERNET` | Belum | Wajib untuk iklan & billing |
| Izin `AD_ID` | Belum | Dari manifest AdMob; deklarasikan |
| Consent (UMP) | Belum | Untuk personalized ads di region yang butuh |
| Filter kategori iklan | Belum | Blokir pinjol, crypto, judi |
| Deklarasi "financial services" | Perlu | Nyatakan pencatat pribadi |
| Email support | Belum | Fase 0 |

**Catatan pembayaran:** Google memotong service fee (15% untuk pendapatan di
bawah US$1 juta/tahun jika memenuhi program, hingga 30%). AdMob membayar
setelah saldo mencapai **US$100** (± Rp 1,6 juta); pada pendapatan kecil,
pembayaran bisa tertunda beberapa bulan. Pajak penghasilan tetap tanggung
jawab pemilik akun.

---

## 7. Detail teknis P0/P1

### 7.1 Onboarding persisten

**Masalah:** `OnboardingScreen` selalu menjadi `home` di `main.dart`; key
`SettingsRepository.keyOnboarded` belum pernah ditulis/dibaca.

**Solusi:**
- Buat `OnboardingGate` (ConsumerWidget) yang membaca setting lewat provider.
- Tampilkan loading singkat → onboarding (jika belum) atau `AppHomeShell`.
- Tulis `onboarded = true` saat tombol "Mulai" ditekan.
- Tambahkan "Lihat lagi panduan" di Pengaturan (opsional).
- Test: gate menampilkan onboarding saat key kosong, langsung shell saat `true`.

**File:** `lib/main.dart`, `lib/features/onboarding/onboarding_screen.dart`,
`lib/core/providers.dart`, test baru.

---

### 7.2 Pemasukan & kategori

**Masalah:** 9 kategori default semuanya `expense`; filter input untuk
`income` menghasilkan daftar kosong.

**Solusi:**
- Tambah default `Uang Saku 💰 #3FB984` bertipe `income`.
- `seedDefaultsIfEmpty()`:
  - jika tabel kosong → seed 10 kategori;
  - jika sudah ada data tetapi **tidak ada kategori income** → tambah
    `Uang Saku` (idempoten; cek termasuk kategori arsip).
- Update test yang mengharapkan 9 kategori → 10.
- UI kelola kategori (P1): tambah/ubah/arsip/pulihkan; nama ≤ 20 karakter;
  emoji & warna; kategori default hanya bisa diarsipkan.
- Riwayat/dashboard memakai **semua kategori** (termasuk arsip) untuk nama
  lama; input & budget hanya kategori aktif.

**File:** `category_repository.dart`, `providers.dart`,
`summary_providers.dart`, `dashboard_screen.dart`, `history_screen.dart`,
layar baru `features/categories/`, test.

---

### 7.3 Riwayat: filter & performa

- Dua filter: bulan (dari data yang ada) dan kategori; opsi "Semua".
- Filter di memori untuk v1; pindahkan ke query Drift jika > 2.000 baris.
- Pull-to-refresh = invalidate provider.
- Empty state filter + tombol reset.
- Index Drift pada `transactions(date)`, `transactions(categoryId)`,
  `transactions(deletedAt)` (schema v3 + build_runner + test migrasi).
- Pertimbangkan pagination 100 baris.

**File:** `history_screen.dart`, `transaction_repository.dart`,
`app_database.dart`, test filter & migrasi.

---

### 7.4 Pengingat harian

- Dependency: `flutter_local_notifications` **^22.x** (v23 butuh compileSdk 37;
  project masih 36), `timezone`, `flutter_timezone`.
- `NotificationService`: init, izin Android 13+, jadwal harian
  (`inexactAllowWhileIdle`, tanpa exact alarm), batalkan, reschedule saat app
  dibuka.
- Pengaturan: switch + time picker (default 20:00), simpan di tabel settings.
- Pesan: "Hey, udah catat hari ini belum? 💰".
- Android: receiver plugin + `RECEIVE_BOOT_COMPLETED` + desugaring Gradle.
- Windows tidak mendukung jadwal harian → sembunyikan section.
- Test: pure function `nextReminderTime(now, hour, minute)`.

**File:** `pubspec.yaml`, `android/app/src/main/AndroidManifest.xml`,
`android/app/build.gradle.kts`, service baru, `settings_screen.dart`, test.

---

### 7.5 Backup/restore & ekspor

**Masalah:** CSV disimpan ke `getApplicationDocumentsDirectory()` — folder
privat aplikasi; user tidak bisa menemukannya.

**Solusi:**
- Ekspor CSV → tulis ke cache lalu bagikan lewat `share_plus`.
- Backup JSON penuh:
  ```json
  {
    "format": "monseeva-backup",
    "version": 1,
    "exportedAt": "2026-12-08T...",
    "categories": [],
    "transactions": [],
    "budgets": [],
    "goals": [],
    "settings": {}
  }
  ```
- Impor: `file_picker` → validasi format/versi → konfirmasi
  ("Ganti semua data saat ini?") → transaksi DB → refresh provider.
- Beri tahu bahwa file backup tidak terenkripsi.
- Test round-trip: ekspor → impor ke DB kosong → data sama.

**File:** `core/utils/backup_service.dart`, `settings_screen.dart`,
`pubspec.yaml`, test.

---

### 7.6 Dark mode konsisten

Audit semua pemakaian `AppColors.background`, `AppColors.surface`,
`AppColors.textPrimary`, `AppColors.borderLight` di dashboard, riwayat, input
sheet, budget, goals, pengaturan, dan widget kartu.

**Solusi:** gunakan `Theme.of(context).colorScheme` atau token `AppColors.dark*`.
Tambah widget test yang merender layar utama dengan `ThemeMode.dark`.

---

### 7.7 Tanggal transaksi

- Baris tanggal di `input_sheet.dart` (default hari ini).
- Saat edit, pakai tanggal lama; user bisa mengubah.
- `showDatePicker(firstDate: 10 tahun lalu, lastDate: hari ini)`.
- Simpan `selectedDate` (bukan `DateTime.now()`).
- Test: transaksi kemarin muncul di grup tanggal yang benar.

---

### 7.8 Performa & reliabilitas

- Index DB (lihat 7.3) + query per bulan untuk dashboard.
- `flutter build appbundle --release --analyze-size`.
- Uji di HP low-end (RAM 3 GB) dan mode hemat baterai.
- Operasi tulis DB di background isolate (Drift sudah mendukung).
- Jangan inisialisasi SDK iklan sebelum frame pertama; tunda 1–2 detik.

---

### 7.9 Iklan AdMob (P0 monetisasi)

**Dependency:** `google_mobile_ads` **^9.2.0** (Android/iOS). Platform lain
(Windows/web/preview) harus menonaktifkan iklan.

**Setup:**
- Tambah `<uses-permission android:name="android.permission.INTERNET"/>`.
- Tambah meta-data `com.google.android.gms.ads.APPLICATION_ID` di manifest.
- Gunakan **test app ID & test ad unit** saat debug:
  - App ID: `ca-app-pub-3940256099942544~3347511713`
  - Banner Android: `ca-app-pub-3940256099942544/6300978111`
- ID produksi dibuat di AdMob dan dimasukkan lewat konfigurasi build
  (bukan hardcode tersebar).

**Arsitektur:**
- `AdService`: inisialisasi, load banner, status `AdState`
  (`notLoaded/loading/loaded/failed/hidden`).
- `AdBanner` widget: `SizedBox.shrink()` jika premium/offline/gagal.
- `adsRemovedProvider` (dari settings) → semua `AdBanner` langsung hilang.
- `isSupported` hanya Android/iOS; Windows/web/test menampilkan `SizedBox`.
- Placements v1:
  - Dashboard: banner di akhir `ListView` (setelah konten, sebelum padding
    bawah).
  - Riwayat: banner di akhir `ListView`; native card menyusul jika aman.
- Jangan taruh banner di bawah FAB/navigasi atau menutupi tombol.
- Muat ulang banner saat kembali ke layar, dengan jeda minimal 60 detik.
- Tangani `onAdFailedToLoad` tanpa SnackBar/error ke user.

**Consent & konten:**
- Default **non-personalized ads**.
- Jika memakai personalized: integrasikan UMP SDK, minta consent sebelum
  request iklan, hormati pilihan.
- Di AdMob, blokir kategori: pinjaman, crypto, judi, "cepat kaya", dating.
- Set `tagForChildDirectedTreatment(false)` dan
  `tagForUnderAgeOfConsent(false)`; target audiens 18+.

**Test:**
- Widget test dengan `AdBanner` di platform test → tidak memuat plugin.
- Manual: mode pesawat → banner hilang tanpa error; kembali online → muncul.
- Manual: beli premium → banner hilang di semua layar setelah restart.

---

### 7.10 Premium bebas iklan (P0 monetisasi)

- Plugin `in_app_purchase` (versi terbaru yang kompatibel).
- Produk **non-consumable**: `monseeva_no_ads`.
- Harga Play Console: Rp 10.000 early bird → Rp 15.000.
- Alur:
  1. `queryProductDetails` → tampilkan harga dari Play.
  2. `buyNonConsumable` → dengarkan stream → `completePurchase`.
  3. Simpan entitlement `ads_removed = true` di settings.
  4. Semua banner langsung collapse.
  5. `restorePurchases` + query saat startup untuk reinstall.
- Tombol "Pulihkan pembelian" di layar premium.
- Uji dengan **license tester**; jangan memakai uang nyata sebelum yakin.
- Jika pembelian gagal/dibatalkan, jangan ubah entitlement.
- Tambah disclaimer: pembelian sekali bayar, refund mengikuti kebijakan Google.

---

## 8. Strategi harga & proyeksi sederhana

### Asumsi iklan (konservatif)

- Banner RPM Indonesia: **Rp 5.000–15.000 per 1.000 impresi**
  (ekuivalen eCPM US$0,3–1).
- 2–3 impresi per user aktif per hari.
- Fill rate 80–95%; offline = tidak ada iklan.

### Proyeksi gabungan 90 hari (bukan janji)

| Skenario | Install | DAU | Impresi/hari | Iklan/bulan | Premium (2%) | Total 3 bulan |
|---|---:|---:|---:|---:|---:|---:|
| Pesimis | 3.000 | 400 | 800 | ± Rp 190.000 | 60 × Rp 12.000 ≈ Rp 720.000 bruto | ± Rp 1,3 juta bruto |
| Realistis | 6.000 | 900 | 2.000 | ± Rp 480.000 | 120 × Rp 12.000 ≈ Rp 1,4 juta bruto | ± Rp 2,9 juta bruto |
| Optimis | 10.000 | 1.800 | 4.500 | ± Rp 1,1 juta | 200 × Rp 12.000 ≈ Rp 2,4 juta bruto | ± Rp 5,7 juta bruto |

Angka di atas **sebelum** potongan Google 15–30% dan pajak. Konversi premium
bisa lebih rendah (1%) atau lebih tinggi jika iklan terasa mengganggu.

**Break-even biaya wajib** (Play + domain ± Rp 600.000):
- lewat premium: ± **50 penjualan**;
- lewat iklan: ± **3–4 bulan** pada skenario realistis;
- AdMob baru membayar setelah saldo **US$100**.

**Penting:** jangan membeli install berbayar. Dengan ARPU iklan ± Rp 500–1.500
per user aktif per bulan, biaya akuisisi hampir pasti lebih besar. Fokus ke
konten organik dan komunitas kampus.

---

## 9. Legal, privasi, dan kepercayaan

### Kebijakan privasi (wajib, termasuk iklan)

- Identitas pengelola (nama/email).
- Data keuangan: transaksi, kategori, budget, target, pengaturan —
  **disimpan hanya di perangkat**.
- Iklan: Google AdMob dapat memproses **ID perangkat/advertising ID, alamat IP,
  informasi perangkat, dan interaksi iklan** sesuai kebijakan Google.
  Sertakan tautan ke kebijakan privasi Google.
- Dasar pemrosesan, tujuan, dan mitra (Google).
- Personalisasi iklan: cara mematikan lewat pengaturan perangkat, atau
  nyatakan bahwa aplikasi memakai iklan non-personalized.
- Izin: notifikasi (opsional), internet (iklan), pembayaran (Play Billing).
- Hak user: akses, ekspor, hapus semua data.
- Retensi: sampai user menghapus; file backup di luar kendali developer.
- Anak: aplikasi untuk 18+.
- Perubahan kebijakan & kontak.

Rujukan: UU PDP No. 27/2022. Karena data keuangan tidak keluar perangkat,
risiko kepatuhan relatif rendah, tetapi iklan tetap wajib diungkap.

### Ketentuan layanan (garis besar)

- Lisensi penggunaan pribadi.
- Premium: sekali bayar, non-refundable kecuali sesuai kebijakan Google.
- Iklan disediakan pihak ketiga; developer tidak mengontrol isi iklan.
- Data milik user; developer tidak menjamin pemulihan jika tidak ada backup.
- Disclaimer: bukan lembaga keuangan, bukan nasihat investasi/pajak.
- Batasan tanggung jawab; hukum Indonesia.

### Perubahan klaim produk

- Hapus "tanpa tracking" dari materi promosi.
- Ganti dengan: **"Data keuanganmu tidak pernah dikirim ke server kami.
  Iklan dari Google memakai ID perangkat sesuai kebijakan privasi."**
- Update onboarding dan deskripsi Play Store agar konsisten.

---

## 10. Store listing & ASO

### Draft judul
`Monseeva: Catatan Uang Kos` (27 karakter)

### Draft deskripsi singkat (≤80)
`Gratis. Catat uang saku 5 detik, tahu uang aman hari ini. Bebas iklan? Bisa.`

### Poin deskripsi penuh
1. Catat transaksi < 5 detik: keypad, preset, kategori.
2. "Uang aman hari ini" — tahu batas belanja harian.
3. Budget per kategori + peringatan ramah.
4. Target menabung dengan progres.
5. Insight bahasa manusia, bukan jargon.
6. Riwayat rapi per tanggal + filter.
7. Offline-first; data keuangan di HP, tanpa login.
8. Ekspor CSV & backup penuh.
9. Dark mode + pengingat harian.
10. **Gratis didukung iklan; hilangkan iklan sekali bayar.**

### Kata kunci ASO
catatan keuangan, uang kos, budget mahasiswa, finansial mahasiswa,
pencatat pengeluaran, uang saku, tabungan, offline, gratis.

### Screenshot (urutan)
1. Hero dashboard "Uang aman hari ini".
2. Input cepat dengan keypad.
3. Budget progress warna.
4. Target tabungan.
5. Riwayat + filter.
6. Insight card.
7. Dark mode.
8. Layar "Hilangkan iklan".

Jangan menyembunyikan fakta iklan. Play Store menghukum listing yang
menyesatkan; deskripsi harus menyebut iklan dan opsi upgrade.

---

## 11. Metrik & instrumentation

**Tanpa analytics pihak ketiga (v1):**
- Play Console: install, uninstall, rating, crash, ANR.
- AdMob: impresi, fill rate, eCPM, pendapatan.
- Feedback in-app/Google Form.
- Penghitung lokal anonim (opsional): onboarding selesai, transaksi pertama,
  transaksi ke-5, backup dibuat, premium dibeli — tampilkan ringkasan di
  Pengaturan agar transparan.

**Jika nanti memakai analytics (opt-in):**
- Event minimum: `onboarding_complete`, `transaction_created`,
  `filter_used`, `backup_exported`, `backup_imported`, `ad_impression`,
  `paywall_view`, `purchase_success`, `purchase_restore`.
- Jangan kirim nominal, catatan, atau nama kategori (data sensitif).

**KPI 30/60/90 hari:**
- Install → transaksi pertama ≥ 60%.
- Transaksi pertama → transaksi ke-5 dalam 7 hari ≥ 25%.
- Crash-free users ≥ 99,5%.
- Rating ≥ 4,3.
- Premium conversion 1–3%.
- ARPDAU iklan dipantau; jangan menambah iklan jika rating turun.

---

## 12. Risiko & mitigasi

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Pendapatan iklan terlalu kecil | Tidak balik modal | Fokus growth organik; jangan beli install; evaluasi 90 hari |
| Iklan mengganggu & rating turun | Retensi hancur | Banner saja, jauh dari alur input; mudah beli premium |
| Pelanggaran kebijakan iklan | Aplikasi ditolak/dibanned | Test unit, jarak tombol, label native, tanpa interstitial agresif |
| Iklan pinjol/judi muncul | Kepercayaan hancur | Blokir kategori di AdMob; filter konten |
| Privasi/klaim menyesatkan | Penolakan Play | Update kebijakan & copy; non-personalized default |
| SDK iklan bikin crash/lambat | Rating turun | Lazy init, error handling, uji low-end |
| Offline error | UX rusak | Collapse banner; tidak ada error ke user |
| 12 tester sulit dijaga 14 hari | Launch tertunda | Rekrut 20+; ingatkan hari ke-7 |
| Kehilangan keystore | Tidak bisa update | Backup offline 2 lokasi + Play App Signing |
| Konversi premium rendah | Pendapatan kecil | Uji harga & penempatan; tetap jaga fitur gratis |
| Waktu habis di fitur | Tidak pernah rilis | Kunci scope v1; P2 ditunda |

---

## 13. Alternatif: menjual source code / template

Jika tujuan utamanya menjual proyek, bukan membangun produk:

| Item | Keterangan |
|---|---|
| Platform | Gumroad, Lemon Squeezy, CodeCanyon, atau langsung |
| Harga | US$29–79 (template Flutter + Drift + Riverpod + AdMob) |
| Yang perlu disiapkan | Dokumentasi setup, demo APK/web, lisensi komersial, screenshot, changelog, dukungan terbatas |
| Kelebihan | Cepat menghasilkan; tidak perlu 12 tester Play |
| Kekurangan | Volume kecil; pembajakan; tidak ada hubungan pelanggan |
| Perhatian | Font OFL boleh dibundel (sertakan lisensi); jangan klaim merek pihak lain; tentukan lisensi single/team |

Checklist source-code sale:
- [ ] Bersihkan data pribadi & keystore dari paket.
- [ ] Dokumentasi instalasi < 30 menit.
- [ ] Lisensi jelas.
- [ ] Versi demo tanpa ID AdMob produksi.
- [ ] Dukungan 30 hari via email.
- [ ] Harga & kebijakan refund.

Rekomendasi tetap: Play Store dulu karena membangun aset jangka panjang.
Source-code sale bisa menjadi tambahan setelah produk stabil.

---

## 14. Checklist 7 hari pertama

- [ ] Hari 1: putuskan harga & format iklan; daftar Play Console + AdMob;
      buat email support.
- [ ] Hari 1: rekrut 15–20 tester.
- [ ] Hari 2: perbaiki onboarding persisten.
- [ ] Hari 3: tambah kategori income `Uang Saku` + test.
- [ ] Hari 4: backup/restore JSON + share CSV.
- [ ] Hari 5: audit & perbaiki dark mode.
- [ ] Hari 6: filter riwayat + pull-to-refresh.
- [ ] Hari 7: ikon/splash; pasang banner test AdMob; build AAB; mulai
      closed test bila stabil.

---

## 15. Definisi "siap jual"

- [ ] Semua P0 di §3 selesai dan terverifikasi.
- [ ] `flutter test` lulus, `dart analyze` 0 error/0 warning.
- [ ] Build AAB release berhasil dan diuji di HP fisik.
- [ ] Onboarding hanya muncul sekali.
- [ ] Pemasukan, pengeluaran, budget, target, filter, backup/restore terbukti.
- [ ] Dark mode konsisten di semua layar.
- [ ] Kebijakan privasi & ketentuan layanan publik, menyebut AdMob.
- [ ] Data Safety, deklarasi iklan, dan content rating terisi.
- [ ] Banner iklan tampil di dashboard/riwayat, tidak di alur input.
- [ ] Premium bebas iklan + restore terbukti lewat license test.
- [ ] Iklan hilang total setelah pembelian dan tetap hilang setelah restart.
- [ ] Offline: iklan hilang tanpa error; aplikasi tetap berfungsi.
- [ ] Closed test 12+ tester / 14 hari selesai.
- [ ] Play listing lengkap dengan screenshot & ikon.
- [ ] Rencana hotfix & pemantauan pasca-rilis siap.

---

## 16. Lampiran: urutan commit yang disarankan

1. `docs: rencana komersialisasi model iklan`
2. `fix(onboarding): tampilkan onboarding sekali`
3. `fix(category): tambah kategori pemasukan Uang Saku`
4. `feat(backup): ekspor/impor JSON & share CSV`
5. `fix(theme): dark mode konsisten di semua layar`
6. `feat(history): filter bulan & kategori`
7. `feat(notification): pengingat harian`
8. `feat(category): kelola kategori custom`
9. `feat(ads): banner AdMob di dashboard & riwayat`
10. `feat(premium): pembelian bebas iklan & restore`
11. `chore(release): ikon, versi 1.2.0, dokumentasi`

Gunakan branch `feat/…`/`fix/…`, conventional commits, dan PR sebelum merge ke
`master`.
