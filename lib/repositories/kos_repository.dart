import '../models/kos.dart';

/// Kontrak akses data. UI tidak tahu apakah sumbernya Supabase atau contoh.
abstract class KosRepository {
  Future<List<Kos>> fetchAll();

  /// Mengembalikan false bila baris tidak berubah (misalnya ditolak RLS).
  Future<bool> insert(Kos kos);

  Future<bool> update(Kos kos);

  Future<bool> delete(String id);
}
