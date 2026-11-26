import '../models/kos.dart';
import 'kos_repository.dart';

/// Hanya untuk MODE CONTOH ketika --dart-define belum diisi.
/// Data tidak tersimpan permanen dan tidak boleh dipakai sebagai bukti uji backend.
class InMemoryKosRepository implements KosRepository {
  final List<Kos> _items = <Kos>[
    Kos(
      id: 'contoh-1',
      ownerId: 'contoh-owner',
      name: 'Kos Bunga Putih',
      area: 'Singaraja',
      address: 'Jl. Ahmad Yani No. 12',
      price: 900000,
      description: 'Kamar bersih, dekat kampus, ada wifi.',
      rooms: 2,
    ),
    Kos(
      id: 'contoh-2',
      ownerId: 'contoh-owner',
      name: 'Kos Cempaka',
      area: 'Buleleng',
      address: 'Jl. Sudirman No. 45',
      price: 2500000,
      description: 'Akses mudah ke pasar dan terminal.',
      rooms: 0,
    ),
  ];

  @override
  Future<List<Kos>> fetchAll() async =>
      List<Kos>.unmodifiable(_items.reversed.toList());

  @override
  Future<bool> insert(Kos kos) async {
    _items.add(
      Kos(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        ownerId: kos.ownerId,
        name: kos.name,
        area: kos.area,
        address: kos.address,
        price: kos.price,
        description: kos.description,
        rooms: kos.rooms,
      ),
    );
    return true;
  }

  @override
  Future<bool> update(Kos kos) async {
    final int index = _items.indexWhere((Kos item) => item.id == kos.id);
    if (index < 0 || _items[index].ownerId != kos.ownerId) return false;
    _items[index] = kos;
    return true;
  }

  @override
  Future<bool> delete(String id) async {
    final int index = _items.indexWhere((Kos item) => item.id == id);
    if (index < 0) return false;
    _items.removeAt(index);
    return true;
  }
}
