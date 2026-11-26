# AGENTS.md — Aturan kerja agen KosFinder

## Konteks
Project Flutter + Supabase untuk Worksheet 11b. Dokumen acuan, dibaca sesuai kebutuhan: `docs/input/ide.md`, `docs/PRD.md`, `docs/ARCHITECTURE.md`, `docs/TASKS.md`.

## Cara kerja
- Satu task per permintaan. Jangan mengubah file di luar daftar file yang disebut task.
- Rencanakan dulu untuk perubahan yang menyentuh > 3 file. Pilih solusi paling sederhana.
- Jangan menambah package tanpa persetujuan SE. Package yang diizinkan: `flutter`, `supabase_flutter`, `provider`, `flutter_lints`.
- Jawab ringkas: sebut file yang berubah, cara menguji, dan apa yang belum diuji.
- Jika story ambigu, tanyakan; jangan menebak dan jangan memperbaiki diam-diam di kode.

## Keamanan
- Tidak ada URL/anon key/service_role/password yang ditulis di source, test, atau README sebagai nilai asli. Contoh hanya memakai nilai palsu.
- Konfigurasi dibaca dari `--dart-define=SUPABASE_URL` dan `--dart-define=SUPABASE_ANON_KEY`.
- Hak akses ditegakkan dengan Row Level Security di Supabase. UI hanya kenyamanan, bukan pengaman.
- File `.env`, `.env.*`, `google-services.json`, dan APK tidak masuk repository.

## Git
- Satu task / satu dokumen = satu commit. Pesan commit menyebut ID (contoh: `T04: CRUD kos milik sendiri (US05-AC1)`).
- Commit hanya setelah SE menyetujui hasil.

## Definition of Done
- `flutter analyze` bersih, `flutter test` lulus.
- Aplikasi dijalankan di device atau Chrome dan alur task bisa dicoba.
- Perubahan dibatasi sesuai task, dan laporan menyebut yang belum diuji.
- Halaman About menampilkan `2415051074 - Gede Pasek Ary Sugiantara`.
