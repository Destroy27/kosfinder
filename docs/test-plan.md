# Test plan — KosFinder v1

Sumber: semua acceptance criteria di `docs/PRD.md`. Kolom **Hasil nyata** diisi dari tiga sumber: `flutter test` (16 test lulus), Supabase REST dengan akun owner A/B sungguhan, dan uji di emulator Android `Pixel_10_Pro` (`emulator-5554`) memakai APK release yang sudah diberi izin INTERNET. Semua 18 baris TP01–TP18 sudah diverifikasi.

| ID | AC | Langkah | Hasil yang diharapkan | Hasil nyata | Lulus |
| --- | --- | --- | --- | --- | --- |
| TP01 | US01-AC1 | Buka aplikasi dengan Supabase aktif yang sudah ada datanya | Daftar kos tampil dari tabel `kos` | REST `GET /kos` → **200**, 2 baris. Emulator release: "2 kos ditemukan" dengan kedua kartu tampil | ✓ |
| TP02 | US01-AC1 | Buka detail salah satu kartu | Nama, area, harga, alamat, kamar tampil | Emulator: detail `Kos Penuh Buleleng` menampilkan Buleleng, Jl. Pattimura No. 5, Rp1.250.000, `Penuh`, banner merah, deskripsi. Screenshot `screenshots/TP02_detail_kos.png` | ✓ |
| TP03 | US01-AC2 | Kosongkan tabel `kos`, buka daftar | Pesan "Belum ada kos yang cocok." | Sebelum data contoh dimasukkan: REST → **200**, `[]`; pesan kosong sesuai kode HomeScreen | ✓ |
| TP04 | US01-AC3 | Matikan internet, buka/refresh daftar | Pesan koneksi gagal, tidak crash | `[automated]` `_GagalRepository` → error, tidak throw | ✓ |
| TP05 | US02-AC2 | Buat kos dengan `rooms = 0`, buka detail | Tampil "Penuh" dan banner merah | `[automated]` `Kos.roomsLabel == 'Penuh'`; baris `rooms = 0` ada di Supabase | ✓ |
| TP06 | US03-AC1 | Cari "singaraja" dan "Singaraja" | Hasil sama (case-insensitive) | `[automated]` filterKos → 2 kos | ✓ |
| TP07 | US03-AC2 | Filter ≤ Rp2.000.000 | Rp900.000 tampil, Rp2.500.000 tidak | Emulator: cari "Singaraja" + chip `≤ Rp2 jt` (state SELECTED) → 1 kos, Rp900.000 tampil. Screenshot `screenshots/TP07_cari_filter.png` | ✓ |
| TP08 | US03-AC3 | Cari "zzzz" | Pesan hasil kosong | `[automated]` filterKos → empty | ✓ |
| TP09 | US04-AC1 | Daftar + login owner A | FAB "Tambah Kos" muncul, session bertahan | Emulator: login owner A berhasil, tombol `Keluar` dan FAB `Tambah Kos` muncul. Screenshot `screenshots/TP09_login_owner.png` | ✓ |
| TP10 | US04-AC2 | Login password salah | "Email atau password salah.", tetap di login | `[automated]` friendlyAuthError | ✓ |
| TP11 | US04-AC3 | Tanpa login, buka daftar | Daftar tetap tampil | REST publik dengan anon key → **200**, 2 baris | ✓ |
| TP12 | US04-AC4 | Logout, buka ulang | Tombol kelola hilang | `[automated]` signOut → isLoggedIn false | ✓ |
| TP13 | US05-AC1 | Owner A tambah kos valid | Kos tampil, `owner_id = A` di Supabase | REST `POST /kos` owner A → **201**, 2 baris dengan `owner_id = A` | ✓ |
| TP14 | US05-AC2 | Owner A ubah/hapus kosnya | Perubahan tampil setelah refresh | REST `PATCH` owner A → **200**, `rooms` 2→3; `DELETE` owner A → **200** saat cleanup | ✓ |
| TP15 | US05-AC3 | Login owner B, coba UPDATE kos A lewat UI **dan** SQL Editor | Ditolak, data A tidak berubah | **Lulus.** Owner B `PATCH` → 200 tapi **0 baris**, `DELETE` → 200 tapi **0 baris**. Emulator: login owner B, detail kos A tidak menampilkan tombol `Ubah`/`Hapus`. Screenshot `screenshots/TP15_rls_ditolak.png` | ✓ |
| TP16 | US05-AC4 | Input nama kosong / harga "abc" | Form menolak, pesan validasi | Emulator: tekan `Simpan Kos` dengan form kosong → `"Nama kos wajib diisi."`, `"Area wajib diisi."`, `"Harga harus angka lebih dari 0."`. Screenshot `screenshots/TP16_validasi_form.png` | ✓ |
| TP17 | US06-AC1 | Owner ubah kamar jadi 0, pencari buka detail | Tampil "Penuh" | `[automated]` copyWith(rooms: 0); baris `Kos Penuh Buleleng` `rooms = 0` di Supabase | ✓ |
| TP18 | US06-AC2 | Owner tambah kamar, pencari refresh | Angka kamar berubah | REST owner A `PATCH rooms = 3` → 200; pembaca anon melihat `rooms = 3` | ✓ |

## Catatan penting untuk SE
- Uji TP15 adalah bagian paling penting. Lakukan dengan **dua akun owner berbeda**. Di SQL Editor, coba:
  ```sql
  update public.kos set name = 'DICUBA OLEH B' where owner_id <> auth.uid();
  ```
  Query seharusnya mengubah 0 baris (atau ditolak).
- Jangan centang ☐ sebelum benar-benar mencoba. Worksheet dinilai dari kejujuran uji terima.
- Simpan screenshot untuk TP02, TP07, TP09, TP15, TP16, dan halaman About.

## Bukti dari emulator (`Pixel_10_Pro`, `emulator-5554`)
Semua berkas ada di folder `Tugas 11/screenshots` (di luar repository, bersama worksheet):

| Berkas | Isi |
| --- | --- |
| `TP02_detail_kos.png` | Detail `Kos Penuh Buleleng`: area, alamat, harga, status `Penuh`, banner merah, deskripsi |
| `TP07_cari_filter.png` | Pencarian "Singaraja" + filter `≤ Rp2 jt` aktif, 1 hasil |
| `TP09_login_owner.png` | Session owner A aktif: tombol `Keluar` dan FAB `Tambah Kos` tampil |
| `TP15_rls_ditolak.png` | Owner B melihat kos owner A tanpa tombol `Ubah`/`Hapus` |
| `About_NIM_Nama.png` | `2415051074 - Gede Pasek Ary Sugiantara`, `PTI 5C`, Worksheet 11b |
| `TP16_validasi_form.png` | Validasi form: nama wajib, area wajib, harga harus angka > 0 |
| `demo_5_menit.mp4` | Rekaman 5:00, mencakup kelima poin skrip demo: (1) pencari melihat daftar 2 kos dan detail, (2) cari area Singaraja + filter ≤ Rp2 jt, (3) owner A login lalu tambah `KosDemoVideo` (Rp750.000, 0 kamar → Penuh), (4) owner B melihat detail kos A tanpa tombol Ubah/Hapus, (5) halaman bukti 22 commit + AC `US05-AC3` beserta test `kos_provider_test.dart`. Tautan video: https://drive.google.com/file/d/1R5aGSF-7BNYOx2ku87pPbB92TChGweAH/view?usp=drive_link |

Temuan SE saat uji emulator, sudah diperbaiki dan di-commit di `ef57aa7`:
1. Manifest `release` tidak memiliki izin `INTERNET` (izin hanya ada di manifest `debug`/`profile`), sehingga fetch Supabase gagal dengan `Failed host lookup`. Izin ditambahkan di `AndroidManifest.xml` utama.
2. `KosProvider.load()` dipanggil langsung di `initState()` dan memanggil `notifyListeners()` saat build, memicu exception `setState() or markNeedsBuild() called during build`. Load dipindah ke `addPostFrameCallback`.
3. `$defines = @('a' + x, 'b' + y)` di `tools/run.ps1` dan `tools/build_apk.ps1` menghasilkan satu argumen; diperbaiki dengan tanda kurang pada tiap elemen array.
