import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class FakeKosRepository implements KosRepository {
  FakeKosRepository(this._items);

  final List<Kos> _items;
  bool rejectUpdate = false;

  @override
  Future<List<Kos>> fetchAll() async => List<Kos>.of(_items);

  @override
  Future<bool> insert(Kos kos) async {
    _items.add(kos);
    return true;
  }

  @override
  Future<bool> update(Kos kos) async {
    if (rejectUpdate) return false;
    final int index = _items.indexWhere((Kos item) => item.id == kos.id);
    if (index < 0) return false;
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

void main() {
  final Kos milikA = Kos(
    id: 'a',
    ownerId: 'A',
    name: 'Kos A',
    area: 'Singaraja',
    address: '',
    price: 900000,
    description: '',
    rooms: 2,
  );

  test('US01-AC1: load mengisi daftar', () async {
    final KosProvider provider = KosProvider(
      FakeKosRepository(<Kos>[milikA]),
    );
    await provider.load();
    expect(provider.items.length, 1);
    expect(provider.items.first.name, 'Kos A');
  });

  test('US05-AC3: update kos orang lain ditolak sebelum ke repository', () async {
    final FakeKosRepository repo = FakeKosRepository(<Kos>[milikA]);
    final KosProvider provider = KosProvider(repo);
    await provider.load();

    final bool ok = await provider.update(milikA, ownerId: 'B');
    expect(ok, isFalse);
    expect(provider.error, contains('bukan milikmu'));
    expect(repo._items.first.name, 'Kos A');
  });

  test('US05-AC3: RLS menolak update, provider melaporkan', () async {
    final FakeKosRepository repo = FakeKosRepository(<Kos>[milikA])
      ..rejectUpdate = true;
    final KosProvider provider = KosProvider(repo);
    await provider.load();

    final bool ok = await provider.update(milikA, ownerId: 'A');
    expect(ok, isFalse);
    expect(provider.error, contains('RLS'));
  });

  test('US05-AC1: create menambah kos pemilik saat ini', () async {
    final FakeKosRepository repo = FakeKosRepository(<Kos>[]);
    final KosProvider provider = KosProvider(repo);

    final bool ok = await provider.create(
      ownerId: 'A',
      name: 'Kos Baru',
      area: 'Buleleng',
      address: 'Jl. Baru',
      price: 750000,
      rooms: 3,
      description: 'baru',
    );
    expect(ok, isTrue);
    expect(provider.items.length, 1);
    expect(provider.items.first.ownerId, 'A');
  });

  test('US01-AC3: gagal memuat tidak melempar exception', () async {
    final KosProvider provider = KosProvider(_GagalRepository());
    await provider.load();
    expect(provider.error, isNotNull);
    expect(provider.items, isEmpty);
  });
}

class _GagalRepository implements KosRepository {
  @override
  Future<List<Kos>> fetchAll() async => throw Exception('offline');

  @override
  Future<bool> insert(Kos kos) async => false;

  @override
  Future<bool> update(Kos kos) async => false;

  @override
  Future<bool> delete(String id) async => false;
}
