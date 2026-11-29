# ARCHITECTURE — KosFinder v1

## Komponen (pola Screen → Provider → Repository → Supabase)
| Lapisan | Isi | Story |
| --- | --- | --- |
| Screen | Home, Detail, Form, Login, Register, About | US01–US05 |
| Provider (`ChangeNotifier`) | `AuthProvider` (session), `KosProvider` (data + filter + error) | US01–US05 |
| Repository | `KosRepository` (kontrak), `SupabaseKosRepository`, `FakeKosRepository` untuk test | US01, US05 |
| Model | `Kos` + fungsi murni `filterKos()` | US01, US03 |
| Config | `Env`: URL/key dari `String.fromEnvironment` | NFR keamanan |
| Supabase | Postgres tabel `kos`, Auth email, RLS | US04, US05 |

## Layar dan navigasi
`Startup` → (`Home` | `Login` → `Register`). `Home` → `Detail` → `Form` (jika pemilik). `Home` → `Form` (FAB). `Home` → `About`. Pencari yang belum login tetap masuk `Home`.

## Database
Tabel `kos`: `id uuid` (default `gen_random_uuid()`), `owner_id uuid` (FK ke `auth.users` bersifat best-effort; tetap dijaga RLS), `name text`, `area text`, `address text`, `price integer CHECK (price > 0)`, `description text`, `rooms integer CHECK (rooms >= 0)`, `created_at timestamptz`. Harga bertipe **angka**, bukan teks.

RLS: SELECT untuk `anon` + `authenticated`; INSERT hanya dengan `owner_id = auth.uid()`; UPDATE/DELETE hanya jika `owner_id = auth.uid()` (USING dan WITH CHECK). Tidak ada policy admin.

## Konfigurasi
```bash
flutter run --dart-define=SUPABASE_URL=https://CONTOH.supabase.co \
            --dart-define=SUPABASE_ANON_KEY=PUBLISHABLE_KEY_PALSU
```
Nilai asli diisi SE di terminal sendiri; tidak disimpan di repo. Tanpa nilai, aplikasi menampilkan halaman panduan konfigurasi, bukan crash.

## Rilis
`flutter build apk --release --dart-define=...` → APK di `build/app/outputs/flutter-apk/` → GitHub Release `v0.1.0`. APK tidak di-commit. Jika release gagal karena signing, pakai APK debug dan alasan dicatat di README.

## Package
| Package | Alasan | Story |
| --- | --- | --- |
| `supabase_flutter` | Auth + Postgres + RLS | US01, US04, US05 |
| `provider` | state session & daftar tanpa boilerplate | US01–US05 |
| `flutter_lints` | konsistensi analyze | DoD |

## Keputusan (ADR mini)
- **K1: Otorisasi lewat RLS.** Alasan: aturan harus ditegakkan di backend. Konsekuensi: setiap tabel baru wajib punya policy dan diuji dua akun.
- **K2: Repository dapat diganti.** Alasan: test tidak boleh bergantung pada jaringan. Konsekuensi: semua akses data lewat interface `KosRepository`.
- **K3: Filter di aplikasi untuk keyword + harga.** Alasan: satu query sederhana cukup untuk ≤50 kos dan memudahkan test murni. Konsekuensi: dataset besar perlu pagination di versi berikutnya.
