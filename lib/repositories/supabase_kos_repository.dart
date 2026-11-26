import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';
import 'kos_repository.dart';

/// Satu-satunya tempat yang berbicara langsung ke tabel `kos`.
class SupabaseKosRepository implements KosRepository {
  SupabaseKosRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  static const String table = 'kos';

  @override
  Future<List<Kos>> fetchAll() async {
    final List<Map<String, dynamic>> rows = await _client
        .from(table)
        .select()
        .order('created_at', ascending: false);
    return rows.map(Kos.fromMap).toList();
  }

  @override
  Future<bool> insert(Kos kos) async {
    await _client.from(table).insert(<String, dynamic>{
      ...kos.toMap(),
      'owner_id': kos.ownerId,
    });
    return true;
  }

  @override
  Future<bool> update(Kos kos) async {
    final List<Map<String, dynamic>> rows = await _client
        .from(table)
        .update(kos.toMap())
        .eq('id', kos.id)
        .select();
    return rows.isNotEmpty;
  }

  @override
  Future<bool> delete(String id) async {
    final List<Map<String, dynamic>> rows = await _client
        .from(table)
        .delete()
        .eq('id', id)
        .select();
    return rows.isNotEmpty;
  }
}
