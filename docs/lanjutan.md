# Catatan bagian lanjutan (L1–L5)

Bagian L1–L5 di Worksheet 11b bersifat **opsional**. Status pekerjaannya:

| Bagian | Status | Bukti / alasan |
| --- | --- | --- |
| L1 — Riset sebagai sumber utama | Dikerjakan | `docs/research/observasi.md`, `docs/research/insight.md`; story di `docs/PRD.md` sudah memuat `(dari I-01 … I-04)` |
| L2 — Perubahan kebutuhan | Dikerjakan | `docs/research/impact.md`; migrasi tidak dibuat ulang; test dinamai dengan ID AC |
| L3 — ADR mini | Dikerjakan | `docs/ARCHITECTURE.md`, bagian "Keputusan (ADR mini)" K1–K3 |
| L4 — Edge Functions | **Tidak dikerjakan (tidak perlu)** | PRD tidak memuat validasi yang harus dipindah ke server dan tidak ada rahasia yang dipakai aplikasi. Hak akses sudah ditegakkan RLS; validasi harga/nama ada di form dan di `CHECK` database. Sesuai petunjuk worksheet: "Jika tidak ada kebutuhan itu, tidak perlu dikerjakan." |
| L5 — CI GitHub Actions | **Tidak dikerjakan (terkendala izin token)** | Token GitHub yang tersedia tidak memiliki scope `workflow`, sehingga GitHub menolak push berkas `.github/workflows/ci.yml`. Pemeriksaan kualitas tetap dijalankan lokal: `flutter analyze` bersih dan `flutter test` 16/16 lulus. |

Kedua bagian yang tidak dikerjakan sengaja tidak dicentang di worksheet, dan alasannya
dituliskan langsung di sana agar tidak disangka terlewat.
