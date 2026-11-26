# Ide: KosFinder

## Pengguna
- **Pencari kos**: mahasiswa/masyarakat yang mencari kos di sekitar kampus. Tidak perlu login untuk melihat daftar dan detail.
- **Pemilik kos**: orang yang mempublikasikan kosnya. Perlu login untuk menambah, mengubah, dan menghapus **kos miliknya sendiri**.

## Masalah
Info kos tersebar di media sosial, grup WhatsApp, dan mulut ke mulut. Pencari sulit membandingkan harga dan lokasi. Pemilik kesulitan memperbarui data kos ketika kamar sudah terisi.

## Yang diharapkan bisa dilakukan
- Pencari: melihat daftar kos dari Supabase, membuka detail, mencari berdasarkan area/nama, menyaring harga maksimum, melihat jumlah kamar (0 = "Penuh").
- Pemilik: mendaftar, login, logout, menambah kos, mengubah dan menghapus kos miliknya sendiri.

## Batasan versi 1
- Android (Flutter) + Supabase (Postgres, Auth, RLS). Tidak ada server sendiri.
- **Tidak dibuat**: pembayaran online, chat, ulasan/rating, rekomendasi AI, verifikasi identitas, upload foto, peta, notifikasi push, panel admin.
- Hak akses ditegakkan oleh RLS di Supabase, bukan hanya dengan menyembunyikan tombol.
- NIM dan Nama tampil di halaman About: `2415051074 - Gede Pasek Ary Sugiantara`.

## Bahan pendukung
- Worksheet 11b (Vibe Coding Terstruktur).
- Pengalaman Worksheet 7 (REST/DB), 9 (Auth/RLS), 10 (perangkat & Supabase).
