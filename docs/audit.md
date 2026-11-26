# Audit kode (Prompt 13) — temuan agen

Pemeriksaan terhadap `docs/PRD.md`, `AGENTS.md`, dan seluruh kode. **Tidak ada kode yang diubah saat audit ini.**

| # | Temuan agen | Tingkat | Benar? (cek SE) | Tindakan |
| --- | --- | --- | --- | --- |
| 1 | Supabase tidak melempar exception ketika UPDATE/DELETE ditolak RLS; hasilnya daftar kosong. Jika return value diabaikan, UI akan mengira sukses. | Tinggi |  | Sudah diperbaiki: `SupabaseKosRepository.update/delete` mengembalikan `bool` dari `rows.isNotEmpty`, dicek di `KosProvider`. Uji TP15 tetap wajib. |
| 2 | Mode contoh (tanpa `--dart-define`) memakai data palsu. Jika dianggap sebagai bukti backend, penilaian bisa salah. | Sedang |  | Sudah diperbaiki: banner kuning "MODE CONTOH" di Home/Login. SE harus menjalankan dengan URL/key asli untuk uji terima. |
| 3 | `String.fromEnvironment` tidak berubah saat hot reload; perubahan `--dart-define` butuh restart penuh. | Rendah |  | Dicatat di README: build ulang setelah mengganti nilai. |
| 4 | Filter dilakukan di aplikasi setelah `fetchAll()`. Jika dataset > 50 kos, semua baris tetap diunduh. | Rendah |  | Sesuai K3 (scope v1). Perlu pagination di versi berikutnya. |
| 5 | `flutter create` menghasilkan test `MyApp` yang tidak ada; analyze gagal sebelum diganti. | Rendah |  | Sudah diperbaiki: `test/widget_test.dart` kini menguji halaman About. |
| 6 | Tidak ada key/service_role/password di repository. `.env` dan `.env.*` masuk `.gitignore`. | — |  | Tetap dipertahankan; periksa lagi sebelum rilis. |
| 7 | Build release gagal karena cache Kotlin inkremental tidak bisa ditutup (pub cache di C:, project di D:). | Sedang |  | Sudah diperbaiki: `kotlin.incremental=false` di `android/gradle.properties`. `flutter build apk --release` berhasil. |
