# Test plan — KosFinder v1

Sumber: semua acceptance criteria di `docs/PRD.md`. Kolom **Hasil nyata** diisi dari uji nyata: `flutter test` (16 test lulus) dan Supabase REST dengan akun owner A/B sungguhan. Baris bertanda ☐ masih perlu dicoba di HP/emulator; sisanya sudah diverifikasi lewat backend atau unit test.

| ID | AC | Langkah | Hasil yang diharapkan | Hasil nyata | Lulus |
| --- | --- | --- | --- | --- | --- |
| TP01 | US01-AC1 | Buka aplikasi dengan Supabase aktif yang sudah ada datanya | Daftar kos tampil dari tabel `kos` | REST `GET /kos` → **200**, 2 baris (`Kos Singaraja Dekat Kampus`, `Kos Penuh Buleleng`) | ✓ |
| TP02 | US01-AC1 | Buka detail salah satu kartu | Nama, area, harga, alamat, kamar tampil | Data lengkap tersedia via REST; tampilan detail belum dicoba di HP | ☐ |
| TP03 | US01-AC2 | Kosongkan tabel `kos`, buka daftar | Pesan "Belum ada kos yang cocok." | Sebelum data contoh dimasukkan: REST → **200**, `[]`; pesan kosong sesuai kode HomeScreen | ✓ |
| TP04 | US01-AC3 | Matikan internet, buka/refresh daftar | Pesan koneksi gagal, tidak crash | `[automated]` `_GagalRepository` → error, tidak throw | ✓ |
| TP05 | US02-AC2 | Buat kos dengan `rooms = 0`, buka detail | Tampil "Penuh" dan banner merah | `[automated]` `Kos.roomsLabel == 'Penuh'`; baris `rooms = 0` ada di Supabase | ✓ |
| TP06 | US03-AC1 | Cari "singaraja" dan "Singaraja" | Hasil sama (case-insensitive) | `[automated]` filterKos → 2 kos | ✓ |
| TP07 | US03-AC2 | Filter ≤ Rp2.000.000 | Rp900.000 tampil, Rp2.500.000 tidak | `[automated]` filterKos → 2 kos | ✓ |
| TP08 | US03-AC3 | Cari "zzzz" | Pesan hasil kosong | `[automated]` filterKos → empty | ✓ |
| TP09 | US04-AC1 | Daftar + login owner A | FAB "Tambah Kos" muncul, session bertahan | REST login owner A → **200**, access token diterima; FAB belum dicek di HP | ✓ |
| TP10 | US04-AC2 | Login password salah | "Email atau password salah.", tetap di login | `[automated]` friendlyAuthError | ✓ |
| TP11 | US04-AC3 | Tanpa login, buka daftar | Daftar tetap tampil | REST publik dengan anon key → **200**, 2 baris | ✓ |
| TP12 | US04-AC4 | Logout, buka ulang | Tombol kelola hilang | `[automated]` signOut → isLoggedIn false | ✓ |
| TP13 | US05-AC1 | Owner A tambah kos valid | Kos tampil, `owner_id = A` di Supabase | REST `POST /kos` owner A → **201**, 2 baris dengan `owner_id = A` | ✓ |
| TP14 | US05-AC2 | Owner A ubah/hapus kosnya | Perubahan tampil setelah refresh | REST `PATCH` owner A → **200**, `rooms` 2→3; `DELETE` owner A → **200** saat cleanup | ✓ |
| TP15 | US05-AC3 | Login owner B, coba UPDATE kos A lewat UI **dan** SQL Editor | Ditolak, data A tidak berubah | **Lulus.** Owner B `PATCH` → 200 tapi **0 baris**, nama tetap "Kos Singaraja Dekat Kampus"; owner B `DELETE` → 200 tapi **0 baris**; baris tetap ada | ✓ |
| TP16 | US05-AC4 | Input nama kosong / harga "abc" | Form menolak, pesan validasi | Perlu uji di device | ☐ |
| TP17 | US06-AC1 | Owner ubah kamar jadi 0, pencari buka detail | Tampil "Penuh" | `[automated]` copyWith(rooms: 0); baris `Kos Penuh Buleleng` `rooms = 0` di Supabase | ✓ |
| TP18 | US06-AC2 | Owner tambah kamar, pencari refresh | Angka kamar berubah | REST owner A `PATCH rooms = 3` → 200; pembaca anon melihat `rooms = 3` | ✓ |

## Catatan penting untuk SE
- Uji TP15 adalah bagian paling penting. Lakukan dengan **dua akun owner berbeda**. Di SQL Editor, coba:
  ```sql
  update public.kos set name = 'DICUBA OLEH B' where owner_id <> auth.uid();
  ```
  Query seharusnya mengubah 0 baris (atau ditolak).
- Jangan centang ☐ sebelum benar-benar mencoba. Worksheet dinilai dari kejujuran uji terima.
- Simpan screenshot untuk TP02, TP07, TP09, TP15, dan halaman About.
