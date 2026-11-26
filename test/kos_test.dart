import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';

void main() {
  test('fromMap mengubah harga dan kamar menjadi angka', () {
    final Kos kos = Kos.fromMap(<String, dynamic>{
      'id': '1',
      'owner_id': 'owner-a',
      'name': 'Kos Contoh',
      'area': 'Singaraja',
      'address': 'Jl. Test',
      'price': 900000,
      'description': 'dekat kampus',
      'rooms': 2,
    });
    expect(kos.price, 900000);
    expect(kos.price, isA<int>());
    expect(kos.priceLabel, 'Rp 900.000 / bulan');
    expect(kos.roomsLabel, '2 kamar tersedia');
  });

  test('kamar 0 berarti Penuh', () {
    final Kos kos = Kos.fromMap(<String, dynamic>{
      'id': '2',
      'owner_id': 'owner-a',
      'name': 'Kos Penuh',
      'rooms': 0,
    });
    expect(kos.isFull, isTrue);
    expect(kos.roomsLabel, 'Penuh');
  });

  test('kepemilikan berdasarkan ownerId', () {
    const Kos kos = Kos(
      id: '3',
      ownerId: 'A',
      name: 'Kos A',
      area: 'Singaraja',
      address: '',
      price: 1000,
      description: '',
      rooms: 1,
    );
    expect(kos.isOwnedBy('A'), isTrue);
    expect(kos.isOwnedBy('B'), isFalse);
    expect(kos.isOwnedBy(null), isFalse);
    expect(kos.copyWith(rooms: 0).roomsLabel, 'Penuh');
  });
}
