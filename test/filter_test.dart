import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/filter.dart';
import 'package:kosfinder/models/kos.dart';

Kos _kos(String name, String area, int price) => Kos(
  id: name,
  ownerId: 'owner',
  name: name,
  area: area,
  address: 'Jl. $area',
  price: price,
  description: '',
  rooms: 1,
);

void main() {
  final List<Kos> data = <Kos>[
    _kos('Kos Mawar', 'Singaraja', 900000),
    _kos('Kos Anggrek', 'Buleleng', 2500000),
    _kos('Kos Melati', 'singaraja', 1500000),
  ];

  test('US03-AC1: pencarian area case-insensitive', () {
    final List<Kos> hasil = filterKos(data, const KosFilter(keyword: 'singaraja'));
    expect(hasil.length, 2);
    expect(hasil.map((Kos k) => k.name), contains('Kos Mawar'));
    expect(hasil.map((Kos k) => k.name), contains('Kos Melati'));
  });

  test('US03-AC2: filter harga maksimum', () {
    final List<Kos> hasil = filterKos(
      data,
      const KosFilter(maxPrice: 2000000),
    );
    expect(hasil.length, 2);
    expect(hasil.map((Kos k) => k.price), isNot(contains(2500000)));
  });

  test('US03-AC3: hasil kosong', () {
    expect(filterKos(data, const KosFilter(keyword: 'zzzz')), isEmpty);
  });

  test('copyWith dapat menghapus filter harga', () {
    const KosFilter filter = KosFilter(maxPrice: 1000000);
    expect(filter.copyWith(clearMaxPrice: true).maxPrice, isNull);
    expect(filter.copyWith(keyword: 'mawar').maxPrice, 1000000);
  });
}
