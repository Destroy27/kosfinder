# PRD — KosFinder v1

## 1. Masalah dan tujuan
Info kos tersebar dan sulit dibandingkan. Tujuan terukur: (a) pencari dapat menemukan kos yang sesuai area dan budget dalam ≤ 3 interaksi; (b) pemilik dapat memperbarui kosnya sendiri tanpa bantuan admin; (c) 0 kasus kos orang lain bisa diubah lewat API langsung (diuji dengan dua akun).

## 2. Pengguna
- **Pencari**: anonim, bisa browsing.
- **Pemilik**: terautentikasi, memiliki satu atau beberapa baris `kos` melalui `owner_id`.

## 3. Scope versi 1
**Masuk:** daftar + detail kos, pencarian area/nama (case-insensitive), filter harga maksimum, register/login/logout, tambah/ubah/hapus kos milik sendiri, jumlah kamar (0 = Penuh), halaman About berisi NIM - Nama, penanganan data kosong dan koneksi gagal.

**TIDAK masuk:** pembayaran, chat, rating/ulasan, rekomendasi AI, upload foto, peta, notifikasi push, panel admin, verifikasi identitas.

## 4. NFR (bisa diuji)
- **Keamanan**: `service_role` tidak pernah dipakai; URL/anon key dibaca dari `--dart-define`; RLS menolak UPDATE/DELETE jika `owner_id != auth.uid()` (uji dua akun).
- **Keandalan**: tanpa internet muncul pesan dan daftar terakhir tidak crash; error backend diterjemahkan ke pesan Indonesia.
- **Kemudahan**: semua aksi utama ≤ 3 tap; input harga dan kamar divalidasi.
- **Performa**: daftar ≤ 50 kos tampil dalam satu permintaan Supabase; pencarian memakai debounce 350 ms.
- **Privasi**: hanya email dan data kos yang disimpan; tidak ada data perangkat yang dikirim.

## 5. User story dan acceptance criteria
**US01 — Lihat daftar kos** (dari I-01)
- US01-AC1: Given ada ≥1 kos di Supabase, When pencari membuka aplikasi, Then daftar kos tampil lengkap dengan nama, area, harga, dan jumlah kamar.
- US01-AC2: Given tabel kos kosong, When halaman dibuka, Then tampil pesan "Belum ada kos" dan tidak ada error merah.
- US01-AC3: Given internet mati, When halaman dibuka/direfresh, Then tampil pesan koneksi gagal dan aplikasi tidak crash.

**US02 — Detail kos** (dari I-01)
- US02-AC1: Given pencari melihat daftar, When mengetuk satu kartu, Then halaman detail menampilkan nama, alamat, area, harga, deskripsi, dan kamar tersedia.
- US02-AC2: Given jumlah kamar = 0, When detail dibuka, Then status tampil "Penuh".

**US03 — Cari dan filter** (dari I-02)
- US03-AC1: Given kos di area "Singaraja", When pengguna mengetik "singaraja", Then kos tersebut tampil (case-insensitive).
- US03-AC2: Given kos Rp900.000 dan Rp2.500.000, When filter maks Rp2.000.000 dipilih, Then hanya Rp900.000 yang tampil.
- US03-AC3: Given tidak ada yang cocok, When pencarian selesai, Then tampil pesan hasil kosong.

**US04 — Akun pemilik** (dari I-03)
- US04-AC1: Given email/password valid, When pemilik login, Then tombol tambah kos muncul dan session tersimpan sampai logout.
- US04-AC2: Given password salah, When login, Then pesan error jelas dan pengguna tetap di halaman login.
- US04-AC3: Given pencari tidak login, When membuka daftar, Then daftar tetap bisa dilihat.
- US04-AC4: Given pemilik logout, When halaman dibuka lagi, Then tombol kelola kos hilang.

**US05 — Kelola kos sendiri** (dari I-03)
- US05-AC1: Given pemilik A login, When menambah kos dengan data valid, Then kos tampil di daftar dengan `owner_id = A`.
- US05-AC2: Given pemilik A mengubah/hapus kos miliknya, When disimpan, Then perubahan tampil di daftar dan detail.
- US05-AC3: Given pemilik B login, When B mencoba UPDATE/DELETE kos milik A (lewat UI atau API langsung), Then Supabase RLS menolak dan data A tidak berubah.
- US05-AC4: Given input harga bukan angka atau nama kosong, When disimpan, Then form menolak dan menunjukkan pesan validasi.

**US06 (bonus) — Ketersediaan kamar** (dari I-04)
- US06-AC1: Given pemilik mengubah jumlah kamar menjadi 0, When pencari membuka detail, Then tampil "Penuh".
- US06-AC2: Given jumlah kamar bertambah, When pencari me-refresh daftar, Then angka kamar ikut berubah.

## 6. Pertanyaan terbuka
- Apakah area boleh kosong? **Keputusan SE:** tidak, wajib diisi agar filter area bermakna.
- Apakah harga 0 diperbolehkan? **Keputusan SE:** tidak, minimal Rp1.
