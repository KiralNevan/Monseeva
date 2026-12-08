# Backend & Sinkronisasi — Desain v1

> Status: **fondasi diimplementasikan** (branch `feat/v1.3-backend-sync`).
> Backend: **Supabase** (Postgres + Auth + Row Level Security).
> Prinsip: **offline-first**. Login dan sinkronisasi bersifat opsional; aplikasi
> tetap bisa dipakai penuh tanpa akun.

## Status implementasi

- [x] Fase A — skema lokal v4, ID deterministik, soft delete budget, migrasi + repair v3
- [x] Fase B — SQL Supabase, RLS, Edge Function hapus akun
- [x] Fase C — konfigurasi, AuthService, layar Akun & Sinkronisasi
- [x] Fase D — SyncApi + SyncService + 6 test fake API
- [x] Fase E — wiring UI akun, sync manual, sync saat login & app dibuka
- [x] Fase F — auth wajib: onboarding → AuthGate → home, Google + email
- [x] Fase G — `supabase_auth_ui`, localization Indonesia, RLS test SQL
- [ ] Fase H — buat project Supabase nyata, deploy function, uji dua
      perangkat + Google OAuth di Android, finalisasi privacy/Data Safety

**Verifikasi:** `flutter test` 81/81 lulus, `dart analyze` 0 issue,
**RLS test lokal 7/7 PASS** (`supabase test db`).
**Versi:** 1.4.0+5.

---

## 1. Tujuan

Menambahkan:

1. Akun opsional (email/password) lewat Supabase Auth.
2. Sinkronisasi dua arah data keuangan antar perangkat:
   kategori, transaksi, budget, dan target.
3. Hapus akun (data cloud + auth) sesuai syarat Google Play.
4. Tetap aman: setiap user hanya bisa mengakses datanya sendiri (RLS).

**Bukan tujuan v1:**

- Realtime sync / kolaborasi.
- Login Google/Apple.
- Sync pengaturan perangkat (tema, pengingat, onboarding).
- Multi-akun dalam satu perangkat.
- Web admin panel.
- Enkripsi end-to-end.

---

## 2. Arsitektur

```
Flutter app (offline-first)
  ├── Drift SQLite lokal  ← sumber utama saat offline
  ├── AuthService         → Supabase Auth (email/password)
  ├── SyncService         → SyncApi (Supabase Postgres)
  └── UI Akun & Sync      → login, sync manual, logout, hapus akun

Supabase
  ├── Auth (auth.users)
  ├── Postgres (categories, transactions, budgets, goals)
  ├── RLS: auth.uid() = user_id
  └── Edge Function: delete-account
```

Tanpa konfigurasi Supabase (`SUPABASE_URL`/`SUPABASE_ANON_KEY` kosong),
aplikasi berjalan seperti sekarang: lokal saja, tanpa login.

---

## 3. Perubahan skema lokal (Drift v3)

Kolom baru:

| Tabel | Kolom baru |
|---|---|
| `categories` | `updatedAt`, `deletedAt`, `syncStatus` |
| `budgets` | `deletedAt`, `syncStatus` |
| `transactions` | sudah ada (`updatedAt`, `deletedAt`, `syncStatus`) |
| `goals` | sudah ada |

Aturan:

- `syncStatus`: `'local'` untuk perubahan lokal, `'pendingDelete'` untuk
  tombstone, `'synced'` setelah berhasil di-push/di-pull.
- Semua query baca mengecualikan `deletedAt IS NOT NULL`.
- `removeBudget()` menjadi **soft delete** (isi `deletedAt` +
  `pendingDelete`), bukan hard delete, agar penghapusan bisa disinkronkan.
- Migrasi aditif v2 → v3 memakai `addColumn`, bukan drop/recreate.

### ID deterministik untuk data bawaan

Agar dua perangkat tidak membuat kategori default ganda:

- ID kategori default = UUIDv5 dari
  `https://monseeva.app/category/<slug>`.
- ID budget = UUIDv5 dari
  `https://monseeva.app/budget/<categoryId>/<year>-<month>`.

Data lama yang masih memakai UUID acak dinormalisasi sekali saat bootstrap:
referensi transaksi/budget dipindahkan ke ID deterministik, lalu baris lama
dihapus. Konflik budget yang sudah ada digabung (pertahankan yang terbaru).

---

## 4. Skema Supabase

Migration ada di `supabase/migrations/`.

Tabel: `categories`, `transactions`, `budgets`, `goals`.

Kolom umum:

- `user_id uuid not null default auth.uid()` → `auth.users(id) on delete cascade`
- `id uuid not null`
- `created_at timestamptz not null default now()`
- `updated_at timestamptz not null` (timestamp edit dari client, UTC)
- `deleted_at timestamptz null`
- Primary key: `(user_id, id)`

Kolom domain mengikuti tabel lokal. Budget punya unique
`(user_id, category_id, year, month)`.

RLS:

```sql
alter table public.transactions enable row level security;

create policy "transactions_select_own"
on public.transactions for select
using ((select auth.uid()) = user_id);

create policy "transactions_write_own"
on public.transactions for all
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);
```

Pola yang sama untuk semua tabel. Anon key boleh ada di aplikasi; **service
role key tidak pernah masuk repo/app**.

---

## 5. Algoritma sync v1 (full sync)

Dipicu saat:

- user berhasil login,
- app dibuka dalam keadaan login,
- tombol "Sync sekarang".

Langkah:

1. **Normalisasi ID** kategori default & budget (lokal).
2. **Pull** semua baris remote milik user (paginasi 1.000 baris).
3. **Merge** per tabel, per `id`:
   - lokal tidak ada → insert.
   - remote `updatedAt` > lokal → timpa lokal, set `syncStatus = synced`.
   - lokal lebih baru → pertahankan; akan di-push.
   - tombstone (`deletedAt`) ikut dipropagasikan.
4. **Push** semua baris lokal (termasuk tombstone) dengan `user_id`,
   `updated_at` UTC, chunk 500 baris.
5. Tandai baris yang berhasil di-push sebagai `synced`.
6. Simpan `last_sync_at` dan `sync_user_id` di `AppSettings`.

Konflik: **last-write-wins berdasarkan `updatedAt` client (UTC)**. Jam
perangkat yang salah bisa memenangkan konflik; ini diterima untuk v1 dan
didokumentasikan. Server tidak mengubah `updated_at`.

Catatan:

- Full sync cukup untuk skala awal (< 10.000 transaksi). Incremental sync
  (`updated_at > last_pull`) menyusul jika data membesar.
- Budget yang ID-nya berbeda tetapi natural key sama akan digabung lewat
  normalisasi deterministik sebelum sync.
- Kategori yang diarsipkan tetap disinkronkan; `isArchived` adalah field biasa.

---

## 6. Auth & kepemilikan data

- Login: email + password. Verifikasi email boleh dimatikan saat development;
  produksi sebaiknya aktif.
- Satu perangkat = satu akun sync. `sync_user_id` disimpan di settings.
- Jika user login dengan akun berbeda dan data lokal masih ada:
  - blokir sync,
  - tampilkan dialog "Data lokal ini milik akun lain. Hapus data lokal untuk
    melanjutkan?".
- Logout tidak menghapus data lokal (tetap bisa dipakai offline). Data cloud
  tetap ada.
- Hapus akun:
  - panggil Edge Function `delete-account` (menghapus semua baris + auth user),
  - setelah sukses, hapus data lokal & logout.
  - Sediakan juga instruksi hapus akun di halaman privacy policy (syarat Play).

---

## 7. UI

Pengaturan → **Akun & Sinkronisasi**:

**Belum login**
- Penjelasan singkat: data tetap lokal; login hanya untuk sync.
- Form email/password + tombol Masuk / Daftar.
- Link "Lupa password" (Supabase reset email).

**Sudah login**
- Email user.
- Status: "Tersinkron <waktu>" / "Belum pernah sync" / error terakhir.
- Tombol **Sync sekarang** (spinner + hasil).
- Tombol **Keluar**.
- Tombol **Hapus akun** (konfirmasi ganda).

Indikator kecil di dashboard (opsional, fase berikutnya).

---

## 8. Privasi & kepatuhan

Karena data keuangan sekarang dapat keluar dari perangkat:

- Privacy policy diperbarui: data disimpan di Supabase (region Singapura),
  email akun, tujuan sync, cara hapus, retensi.
- Play **Data Safety**: deklarasikan email + data keuangan, encrypted in
  transit, dapat dihapus.
- Onboarding menyebut sync **opsional**; tanpa login data tetap lokal.
- Hapus akun tersedia in-app dan via URL web.
- Supabase DPA/region dicatat di dokumen privasi.

---

## 9. Error handling

- Offline / Supabase down: sync gagal dengan pesan ramah; data lokal aman.
- Auth gagal: pesan dari Supabase dipetakan ke bahasa Indonesia.
- Push gagal sebagian: transaksi DB lokal tidak dihapus; `syncStatus` tetap
  `local`/`pendingDelete` sampai berhasil.
- Pull gagal: tidak ada perubahan lokal.
- Konflik tidak memunculkan dialog; LWW berjalan otomatis (v1).

---

## 10. Testing

Unit/widget (tanpa Supabase asli):

- Migrasi v2 → v3 (kolom baru, data lama aman).
- ID default deterministik: dua database menghasilkan ID sama.
- Normalisasi kategori/budget lama.
- Soft delete budget.
- Sync engine dengan `FakeSyncApi`:
  - lokal-only → ter-push.
  - remote-only → ter-pull.
  - remote lebih baru → menang.
  - lokal lebih baru → menang & ter-push.
  - tombstone lokal/remote.
  - budget natural key tidak duplikat.
- Widget test layar Akun dengan `FakeAuthService`.
- Backup/restore tetap kompatibel dengan field baru.

Manual (butuh project Supabase):

- Dua perangkat/emulator, akun sama, buat transaksi di A → muncul di B.
- Hapus di A → hilang di B.
- Offline → online → sync.
- Hapus akun → data cloud & lokal hilang.

---

## 11. Setup Supabase (dilakukan pemilik akun)

1. Buat project gratis di supabase.com (region Singapore).
2. Jalankan SQL di `supabase/migrations/` lewat SQL Editor.
3. Deploy Edge Function `delete-account`:
   ```bash
   supabase functions deploy delete-account
   ```
4. Ambil **Project URL** dan **anon key**.
5. Jalankan app:
   ```bash
   flutter run \
     --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=xxxx
   ```
6. Jangan pernah commit service role key.

---

## 12. Fase implementasi

| Fase | Isi | Deliverable |
|---|---|---|
| A | Skema lokal v3 + ID deterministik + soft delete budget + migrasi | Test lulus |
| B | SQL Supabase + RLS + Edge Function hapus akun | Migration & function |
| C | Konfigurasi Supabase, AuthService, provider auth | Login/logout |
| D | SyncApi + SyncService + test fake | Sync dua arah |
| E | UI Akun & Sinkronisasi + wiring | Fitur terlihat |
| F | Privasi, docs, verifikasi build | Siap diuji dengan project asli |

**Estimasi:** 2–4 minggu untuk versi layak. Fase A–E bisa dikerjakan tanpa
project Supabase (memakai fake); uji end-to-end menunggu kredensial.

---

## 13. Risiko

| Risiko | Mitigasi |
|---|---|
| Jam perangkat salah → konflik salah | Dokumentasikan; pertimbangkan server timestamp di v2 |
| Data lokal milik akun lain | Blokir + opsi reset lokal |
| Sync setengah jalan | Pull dulu, push per chunk, tandai `synced` hanya setelah sukses |
| Kebocoran data | RLS, anon key saja, service role hanya Edge Function |
| Penolakan Play (hapus akun) | Fitur hapus akun in-app + URL web |
| Biaya membesar | Free tier; monitoring; incremental sync nanti |
