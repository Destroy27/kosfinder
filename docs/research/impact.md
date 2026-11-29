# Daftar dampak perubahan (L2)

Perubahan yang dicatat: **status "Penuh" ketika `rooms = 0` ditambahkan sebagai US06 (bonus)**
setelah PRD awal disetujui. Daftar ini dibuat dari `git diff` sebelum berkas turunan diubah,
sesuai alur L2 (SE menyetujui dulu, baru agen memperbarui).

| Bagian terdampak | Perubahan | Status |
| --- | --- | --- |
| `docs/PRD.md` | Tambah US02-AC2 dan US06-AC1/AC2, sumber I-04 | Sudah ada |
| `docs/ARCHITECTURE.md` | Kolom `rooms` dengan `CHECK (rooms >= 0)`; aturan tampil Penuh di Detail | Sudah ada |
| `supabase/migrations/001_init.sql` | Kolom `rooms` sudah disiapkan sejak migrasi awal | Tidak ada perubahan skema |
| `docs/TASKS.md` | Task baru T05 (bukan mengubah T01–T04) | Sudah ada |
| `test/kos_test.dart`, `test/kos_provider_test.dart` | Test dengan ID AC `US06-AC1`, `US06-AC2` | Lulus |
| `docs/test-plan.md` | TP17, TP18 sebagai bukti uji | ✓ |

Aturan yang dipegang:
- Skema tidak dibuat ulang. Karena kolom `rooms` sudah ada di migrasi 001, perubahan ini
  tidak memerlukan migrasi baru. Bila kelak ada perubahan skema, dibuat `002_...sql`,
  bukan menimpa `001_init.sql`.
- Task yang sudah selesai (T01–T04) tidak diubah; perubahan menjadi task baru (T05).
- Setiap test diberi nama dengan ID AC, sehingga kegagalan test menunjuk ke story
  (misalnya `US05-AC3: RLS menolak update, provider melaporkan`).
