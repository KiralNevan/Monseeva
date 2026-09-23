# Monseeva - Product Requirements Document (PRD)

## 📌 Overview

**Monseeva** adalah aplikasi pencatat keuangan yang dirancang khusus untuk mahasiswa yang belum terbiasa mengatur keuangan. Aplikasi ini fokus pada kemudahan penggunaan, tidak menghakimi, dan memberikan insight sederhana dalam bahasa manusia.

---

## 🎯 Target User

- Mahasiswa tingkat sarjana S1
- Belum memiliki kebiasaan mencatat pengeluaran
- Uang saku rutin dari orang tua/kiriman
- Membutuhkan reminder dan insight sederhana
- Mayoritas menggunakan Android

---

## 🚀 Vision

Membantu mahasiswa membangun kesadaran finansial sejak dini dengan cara yang mudah, menyenangkan, dan berkelanjutan.

---

## ✨ Core Principles

1. **Nol Friksi Mencatat** — Catat transaksi di bawah 5 detik
2. **Bahasa Manusia, Bukan Grafik** — Insight ditulis seperti teman memberi saran
3. **Tidak Menghakimi** — Tidak ada peringatan merah menakutkan, fokus ke awareness

---

## 📋 Fitur MVP (Minimum Viable Product)

### 1. Catat Transaksi (< 5 detik)
**User Story:** Sebagai mahasiswa, saya ingin bisa mencatat transaksi dengan cepat sehingga saya tidak akan berhenti menggunakannya karena ribet.

**Requirements:**
- Input jumlah via keypad cepat + preset nominal (Rp5rb, Rp10rb, Rp20rb, Rp50rb)
- Pilih kategori (grid visual dengan ikon & warna)
- Pilih tipe: Masuk/Pengeluaran (pill toggle)
- Tanggal default hari ini (bisa diubah)
- Catatan opsional
- Animasi feedback saat menyimpan sukses

**Acceptance Criteria:**
- Dari buka menu input → simpan ≤ 5 detik
- Keypad responsif, tidak lag
- Preset nominal muncul sebagai chip cepat
- Kategori ditampilkan dalam grid 4 kolom
- Setelah simpan → kembali ke dashboard dengan notification "Tersimpan! 💰"

---

### 2. Dashboard Bulan Ini

**User Story:** Sebagai mahasiswa, saya ingin langsung melihat "uang aman per hari" supaya saya tahu berapa lagi yang boleh saya keluarkan.

**Requirements:**
- Hero Card Gradient besar menampilkan:
  - Judul: "Uang aman hari ini"
  - Angka besar: "RpXX.XXX"
  - Subtext: "Sisa X hari lagi bulan ini"
- 2 Kartu Metrik (2x2 grid):
  - Total Masuk (hijau + badge tren ↑/↓)
  - Total Pengeluaran (pink + badge tren ↑/↓)
- Donut Chart komposisi pengeluaran per kategori
- Pill Toggle "Bulan Ini / Bulan Lalu"
- Header sapaan: "Hai, [Nama] 👋"
- Avatar placeholder atau inisial

**Acceptance Criteria:**
- Angka hero card sangat besar (min 40px bold)
- Gradien hijau→ungu dipakai konsisten
- Badge tren persentase (% naik/turun dari bulan lalu)
- Donut chart dengan legend mini per kategori
- Toggle pill berfungsi swap data bulan ini vs bulan lalu

---

### 3. Riwayat Transaksi

**User Story:** Sebagai mahasiswa, saya ingin lihat semua transaksi saya dikelompokkan per tanggal supaya saya bisa cek pengeluaran saya.

**Requirements:**
- List kartu putih setiap transaksi (per tanggal)
- Struktur grouping by tanggal:
  ```
  Hari ini (3)
    └─ Ikon + Nama Kategori + Note
       Nominal | Waktu
  
  Kemarin (2)
    ...
  ```
- Filter bulan & kategori (pull-to-refresh)
- Edit & hapus dengan swipe/long-press
- Format Rupiah rapi (Rp25.000)
- Empty state ramah: "Belum ada catatan nih. Yuk mulai catat!"

**Acceptance Criteria:**
- Setiap kartu lebar penuh screen height < 150px
- Ikon kategori berwarna bulat (32px)
- Nominal kanan: merah untuk keluar, hijau untuk masuk
- Edit: modal bottom sheet dengan form sama seperti input
- Delete: konfirmasi dialog "Yakin mau hapus?"
- Pull-to-refresh memuat ulang data terbaru

---

### 4. Kategori Default Anak Kos

**Data Seeding:**
Saat pertama kali app dibuka, seeder otomatis tambahkan kategori berikut:
- Makan/Minum (🍜 oranye)
- Transport (🚌 biru)
- Kos/Kontrakan (🏠 ungu)
- Kuota/Internet (📱 hijau)
- Kebutuhan Kuliah (📚 kuning)
- Nongkrong (☕ pink)
- Laundry (👕 cyan)
- Kesehatan (💊 teal)
- Lain-lain (⚪ abu-abu)

**Requirements:**
- Setiap kategori punya: icon emoji/name, warna utama, type (expense/income)
- User bisa custom nama kategori, ubah icon, arsipkan (tapi tidak hapus default)
- Default tidak bisa dihapus (canya di-arsipkan), user bisa tambah kategori baru

**Acceptance Criteria:**
- Saat install pertama kali → semua kategori default sudah siap pakai
- Custom kategori: nama max 20 karakter
- Update kategori: mengubah hanya nama/icon (tidak menghapus data lama)

---

### 5. Database Lokal (Offline First)

**Requirements:**
- Semua data tersimpan lokal di HP (SQLite via Drift)
- Tanpa login/account requirement
- Data privacy maksimal
- Struktur ready untuk cloud sync nanti (sync_status, updated_at)

**Schema Utama:**
```sql
transactions (
  id UUID PRIMARY KEY,
  type ENUM(income|expense) NOT NULL,
  amount INT NOT NULL, -- dalam rupiah
  category_id UUID NOT NULL,
  note TEXT,
  date DATE NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP,
  deleted_at TIMESTAMP, -- soft delete
  sync_status ENUM(local|synced|pendingDelete) DEFAULT 'local'
)

categories (
  id UUID PRIMARY KEY,
  name TEXT NOT NULL,
  icon TEXT NOT NULL,
  color TEXT NOT NULL,
  type ENUM(income|expense) NOT NULL,
  is_default BOOLEAN DEFAULT FALSE,
  is_archived BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT NOW()
)

settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL,
  updated_at TIMESTAMP DEFAULT NOW()
)
```

**Acceptance Criteria:**
- CRUD transaksi berhasil unit test
- Seeder default categories jalan saat pertama run
- Soft delete tidak menghapus row, tapi mark `deleted_at`
- Query filter by month, category, type berhasil

---

## 🔥 Fitur Next Phase (V1.1)

Setelah validasi MVP, lanjut ke fitur berikut:

### 6. Budget Per Kategori
- Set limit bulanan per kategori
- Progress bar dengan warna dinamis (hijau <80%, oranye 80-100%, merah >100%)
- Notifikasi warning jika 90% budget terpakai

### 7. Insight Otomatis
- Kalimat bahasa Indonesia tiap hari:
  - "Jajan kamu naik 40% dibanding minggu lalu"
  - "Selamat! Kamu hemat 15% dari bulan kemarin"
  - "Hati-hati! Pengeluaran makan 2x lebih banyak dari biasanya"

### 8. Target Menabung (Goals)
- Buat goal: misal "Laptop Baru - Rp15.000.000"
- Progress bar dengan alokasi dana
- Bisa set target monthly saving

### 9. Pengingat Harian
- Notifikasi push customizable jam
- Pesan friendly: "Hey, udah catat hari ini belum? 💰"
- Bisa dimatikan kapan saja

### 10. Statistik Sederhana
- Pie/bar chart per kategori
- Trend mingguan/bulanan
- Export CSV (manual button)

---

## ❌ Scope Out (Tidak dilakukan sekarang)

- Multi-wallet/rincian rekening rumit
- Investasi tracking
- Utang-piutang antar teman
- Laporan pajak/akuntansi profesional
- Cloud sync (diatur dulu offline first)
- Multi-currency
- Scan struk (OCR)
- Split bill
- Gamifikasi/streak/badge

---

## 📈 Success Metrics (KPIs)

Untuk MVP initial release:

1. **Onboarding Success Rate** — % user selesai onboarding (target: >70%)
2. **Day 1 Retention** — % user buka app lagi hari pertama (target: >50%)
3. **Day 7 Retention** — % user aktif minggu pertama (target: >30%)
4. **Average Transactions per Day** — rata-rata transaksi per user aktif (target: >3)
5. **Session Duration** — durasi session wajar 1-3 menit, bukan 10+ menit (tanda UX baik)

---

## 🛠️ Tech Stack

- **Framework**: Flutter 3.24+
- **State Management**: Riverpod 2.4
- **Database**: Drift (SQLite)
- **Notifications**: flutter_local_notifications
- **Charts**: fl_chart
- **Fonts**: Plus Jakarta Sans (bundled)
- **Architecture**: Feature-first dengan Repository Pattern
- **Language**: Bahasa Indonesia

---

## 🗺️ Roadmap

| Milestone | Timeline | Deliverable |
|-----------|----------|-------------|
| Fase 1: Setup | Minggu 1 | Proyek Flutter + theme + widget core |
| Fase 2: Data Layer | Minggu 1-2 | Drift schema + seed + repository test |
| Fase 3: Core UI | Minggu 2-3 | Dashboard + Input + History UI |
| Fase 4: Integration | Minggu 3-4 | Connect UI ↔ Data + polish |
| Beta Testing | Minggu 5 | 10-20 mahasiswa beta tester |
| V1.1 Launch | Minggu 7 | Budget + insight + notification |

---

## 📝 Notes

- Dokumentasi desain lengkap ada di `design.md`
- Arsitektur code mengikuti pola feature-first + clean-ish
- Fokus MVP = validasi apakah user mau konsisten pakai, bukan fitur lengkap
- Siap untuk scale ke cloud sync setelah phase 2
