# Kebijakan Privasi Monseeva

> **DRAF** — ganti `[ISI EMAIL SUPPORT]` dan `[ISI NAMA/LEMBAGA]` sebelum
> dipublikasikan. Halaman ini dirancang untuk di-host sebagai halaman statis
> (mis. GitHub Pages) dan dipasang di Play Console.

Terakhir diperbarui: 8 Desember 2026.

## 1. Siapa kami

Monseeva adalah aplikasi pencatat keuangan pribadi untuk mahasiswa.
Pengelola: `[ISI NAMA/LEMBAGA]`.
Kontak: `[ISI EMAIL SUPPORT]`.

## 2. Data yang diproses

**Tanpa akun (mode lokal):**

- Transaksi, kategori, budget, target tabungan, dan pengaturan.
- Semua data ini disimpan **hanya di perangkat kamu** menggunakan SQLite.
- Kami tidak memiliki akses ke data tersebut.

**Dengan akun sync (opsional):**

- Alamat email dan kredensial login (dikelola Supabase Auth).
- Transaksi, kategori, budget, dan target tabungan.
- Data disimpan di server **Supabase** (region Singapura) agar bisa
  disinkronkan antar perangkat.
- Data dikirim melalui koneksi terenkripsi (HTTPS/TLS).
- Setiap akun hanya bisa mengakses datanya sendiri (Row Level Security).

**Pembelian (jika tersedia):**

- Pembelian "bebas iklan" diproses oleh Google Play. Kami tidak menerima
  nomor kartu atau data pembayaran kamu.

**Iklan (jika diaktifkan):**

- Google AdMob dapat memproses ID perangkat/advertising ID, alamat IP, dan
  informasi perangkat untuk menampilkan iklan.
- Kami tidak menjual data ke pihak ketiga.
- Iklan dapat dinonaktifkan permanen dengan membeli versi bebas iklan.

## 3. Tujuan pemrosesan

- Menyediakan fitur pencatatan dan ringkasan keuangan.
- Menyinkronkan data antar perangkat jika kamu mengaktifkan akun.
- Memproses pembelian dan menampilkan iklan (jika aktif).
- Menjaga keamanan dan mencegah penyalahgunaan.

## 4. Dasar pemrosesan

- Persetujuan kamu saat membuat akun sync.
- Pelaksanaan layanan yang kamu minta.
- Kepentingan sah untuk keamanan dan pencegahan penyalahgunaan.

## 5. Berbagi data

Kami tidak menjual data kamu. Data hanya dibagikan kepada:

- **Supabase** — penyedia database & autentikasi.
- **Google Play** — pembelian dalam aplikasi.
- **Google AdMob** — jika iklan diaktifkan.

Mereka memproses data sesuai kebijakan privasi masing-masing.

## 6. Penyimpanan & retensi

- Data lokal disimpan sampai kamu menghapusnya atau menghapus aplikasi.
- Data cloud disimpan selama akun aktif.
- Menghapus akun akan menghapus data cloud dan data lokal di perangkat.
- File backup yang kamu buat sendiri berada di luar kendali kami.

## 7. Hak kamu

- Melihat dan mengekspor data (CSV/JSON).
- Memperbaiki data.
- Menghapus semua data lokal.
- Menghapus akun beserta data cloud melalui Pengaturan → Akun &
  Sinkronisasi → Hapus akun.
- Menarik persetujuan sync dengan keluar dari akun.

Permintaan dapat dikirim ke `[ISI EMAIL SUPPORT]`.

## 8. Keamanan

- Data lokal berada di penyimpanan privat aplikasi.
- Data cloud dilindungi autentikasi dan Row Level Security.
- Koneksi memakai TLS.
- Tidak ada sistem yang 100% aman; jaga password dan backup kamu.

## 9. Anak

Aplikasi ditujukan untuk pengguna **18 tahun ke atas**. Kami tidak dengan
sengaja mengumpulkan data anak di bawah 18 tahun.

## 10. Perubahan kebijakan

Perubahan akan diumumkan di halaman ini. Tanggal pembaruan tercantum di atas.

## 11. Kontak

`[ISI EMAIL SUPPORT]`

Kebijakan ini mengacu pada UU No. 27 Tahun 2022 tentang Pelindungan Data
Pribadi (UU PDP).
