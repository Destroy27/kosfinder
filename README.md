# KosFinder — Worksheet 11b (Vibe Coding Terstruktur)

Aplikasi Flutter Android untuk mencari kos dengan backend **Supabase** (Postgres + Auth + Row Level Security). Dibuat sebagai hasil praktik "vibe coding terstruktur": dokumen -> task kecil -> kode + test -> uji terima -> rilis.

| Identitas | Isian |
| --- | --- |
| Nama | Gede Pasek Ary Sugiantara |
| NIM | 2415051074 |
| Kelas | PTI 5C |
| Mata kuliah | Pemrograman Mobile |
| Dosen | Dr. Ir. I Ketut Resika Arthana, S.T., M.Kom. |
| Teaching Assistant | Made Yuda Sadewa, S.Pd. |

## Fitur versi 1
- Pencari (tanpa login): lihat daftar kos, detail, cari area/nama (case-insensitive), filter harga maksimum, status "Penuh" saat kamar 0.
- Pemilik: daftar, login, logout, tambah/ubah/hapus **kos milik sendiri**.
- Keamanan: RLS di Supabase yang menolak perubahan kos orang lain, termasuk lewat API langsung.
- Halaman About menampilkan `2415051074 - Gede Pasek Ary Sugiantara`.

Tidak termasuk: pembayaran, chat, rating, upload foto, peta, notifikasi push, panel admin.

## Arsitektur singkat
`Screen -> Provider (ChangeNotifier) -> KosRepository -> Supabase`

Dokumen lengkap: `docs/input/ide.md`, `docs/PRD.md`, `AGENTS.md`, `docs/ARCHITECTURE.md`, `docs/TASKS.md`, `docs/test-plan.md`, `docs/audit.md`.

## 1. Siapkan Supabase
1. Buat project gratis di https://supabase.com/dashboard.
2. SQL Editor -> jalankan seluruh isi [`supabase/migrations/001_init.sql`](supabase/migrations/001_init.sql).
3. Authentication -> Providers -> Email: aktifkan. Jika ingin akun langsung login tanpa verifikasi, matikan **Confirm email**.
4. Table Editor -> tambah beberapa kos contoh (kolom `owner_id` akan terisi otomatis dari akun yang login di aplikasi).
5. Project Settings -> API Keys -> salin **Project URL** dan **publishable/anon key**.

> Proyek gratis Supabase dijeda setelah 1 minggu tidak aktif. Buka dashboard sekali sebelum demo.

## 2. Simpan kredensial tanpa memasukkan ke repository
Buat file `.env` di root project (sudah diabaikan Git):

```text
SUPABASE_URL=https://XXXX.supabase.co
SUPABASE_ANON_KEY=sb_publishable_XXXX
```

Jangan pernah memakai `service_role` / secret key di Flutter.

## 3. Jalankan
Tanpa `.env`, aplikasi masuk **MODE CONTOH** dengan data palsu dan banner kuning. Ini hanya untuk melihat UI, bukan bukti uji backend.

```powershell
# Windows PowerShell, dari root project
.\tools\run.ps1
```

Atau manual (nilai contoh, ganti dengan nilai asli Anda):

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://CONTOH.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=PUBLISHABLE_KEY_PALSU
```

Nilai `--dart-define` tertanam saat build. Setelah mengubah `.env`, **restart/build ulang** aplikasi (hot reload tidak cukup).

## 4. Verifikasi
```bash
flutter analyze   # No issues found
flutter test      # 16 test lulus
```

Uji manual wajib sesuai [`docs/test-plan.md`](docs/test-plan.md), terutama **TP15**: dua akun owner, owner B mencoba mengubah kos owner A lewat UI dan SQL Editor. RLS harus menolak.

## 5. Rilis APK
```powershell
.\tools\build_apk.ps1
```
APK ada di `build/app/outputs/flutter-apk/app-release.apk`. APK **tidak** di-commit. Rilis `v0.1.0` sudah dipublikasikan di https://github.com/Destroy27/kosfinder/releases/tag/v0.1.0 (unduhan langsung: https://github.com/Destroy27/kosfinder/releases/download/v0.1.0/app-release.apk).

## 6. Batasan
- Filter dilakukan di aplikasi setelah mengambil seluruh baris; cocok untuk dataset kecil, perlu pagination jika besar.
- Mode contoh tidak menyimpan data permanen.
- Tidak ada validasi server selain constraint dan RLS di database.
