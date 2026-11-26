# TASKS — KosFinder v1

Satu baris = satu task kecil. Urutan vertical slice: setiap slice menghasilkan aplikasi yang bisa dicoba.

| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T01 | Setup koneksi Supabase via `--dart-define`, model `Kos`, daftar + detail kos | US01-AC1/2/3, US02-AC1/2 | `lib/config/env.dart`, `lib/main.dart`, `lib/models/kos.dart`, `lib/repositories/*`, `lib/providers/kos_provider.dart`, `lib/pages/home_page.dart`, `lib/pages/detail_page.dart`, `lib/widgets/*`, `test/*` | Buka daftar dari Supabase; matikan internet; buka detail; kamar 0 → Penuh | todo |
| T02 | Pencarian area/nama (case-insensitive) + filter harga maksimum + hasil kosong | US03-AC1/2/3 | `lib/models/filter.dart`, `lib/providers/kos_provider.dart`, `lib/pages/home_page.dart`, `test/filter_test.dart` | Cari "singaraja", filter Rp2jt,cek kos Rp900rb vs Rp2,5jt, cari "zzzz" | todo |
| T03 | Register, login, logout; pencari tetap bisa melihat daftar | US04-AC1/2/3/4 | `lib/providers/auth_provider.dart`, `lib/pages/login_page.dart`, `lib/pages/register_page.dart`, `lib/pages/home_page.dart`, `test/auth_provider_test.dart` | Daftar akun baru, login salah, logout, buka daftar tanpa login | todo |
| T04 | Tambah, ubah, hapus kos milik sendiri (RLS di backend) | US05-AC1/2/3/4 | `lib/repositories/supabase_kos_repository.dart`, `lib/pages/form_page.dart`, `lib/pages/home_page.dart`, `lib/pages/detail_page.dart`, `test/kos_provider_test.dart` | Owner A CRUD; login owner B, coba ubah kos A lewat UI dan lewat SQL Editor | todo |
| T05 (bonus) | Kelola jumlah kamar dan status Penuh | US06-AC1/2 | `lib/pages/form_page.dart`, `lib/pages/detail_page.dart`, `lib/models/kos.dart`, `test/kos_test.dart` | Ubah kamar jadi 0, cek detail pencari, cek daftar setelah refresh | todo |
