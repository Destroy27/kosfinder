/// Model data kos. Harga dan jumlah kamar bertipe angka.
class Kos {
  const Kos({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.area,
    required this.address,
    required this.price,
    required this.description,
    required this.rooms,
  });

  final String id;
  final String ownerId;
  final String name;
  final String area;
  final String address;
  final int price;
  final String description;
  final int rooms;

  bool get isFull => rooms == 0;

  bool isOwnedBy(String? userId) => userId != null && userId == ownerId;

  factory Kos.fromMap(Map<String, dynamic> map) {
    return Kos(
      id: (map['id'] ?? '') as String,
      ownerId: (map['owner_id'] ?? '') as String,
      name: (map['name'] ?? '') as String,
      area: (map['area'] ?? '') as String,
      address: (map['address'] ?? '') as String,
      price: (map['price'] as num?)?.toInt() ?? 0,
      description: (map['description'] ?? '') as String,
      rooms: (map['rooms'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
    'name': name,
    'area': area,
    'address': address,
    'price': price,
    'description': description,
    'rooms': rooms,
  };

  /// Format sederhana tanpa package tambahan: 750000 -> Rp 750.000.
  String get priceLabel {
    final String digits = price.toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return 'Rp $buffer / bulan';
  }

  String get roomsLabel => isFull ? 'Penuh' : '$rooms kamar tersedia';

  Kos copyWith({
    String? name,
    String? area,
    String? address,
    int? price,
    String? description,
    int? rooms,
  }) {
    return Kos(
      id: id,
      ownerId: ownerId,
      name: name ?? this.name,
      area: area ?? this.area,
      address: address ?? this.address,
      price: price ?? this.price,
      description: description ?? this.description,
      rooms: rooms ?? this.rooms,
    );
  }
}
