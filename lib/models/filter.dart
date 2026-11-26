import 'kos.dart';

/// Filter murni sehingga bisa diuji tanpa Flutter dan tanpa Supabase.
class KosFilter {
  const KosFilter({this.keyword = '', this.maxPrice});

  final String keyword;
  final int? maxPrice;

  KosFilter copyWith({
    String? keyword,
    int? maxPrice,
    bool clearMaxPrice = false,
  }) {
    return KosFilter(
      keyword: keyword ?? this.keyword,
      maxPrice: clearMaxPrice ? null : maxPrice ?? this.maxPrice,
    );
  }
}

List<Kos> filterKos(List<Kos> items, KosFilter filter) {
  final String term = filter.keyword.trim().toLowerCase();
  return items.where((Kos kos) {
    final bool cocokKata =
        term.isEmpty ||
        kos.name.toLowerCase().contains(term) ||
        kos.area.toLowerCase().contains(term) ||
        kos.address.toLowerCase().contains(term);
    final bool cocokHarga =
        filter.maxPrice == null || kos.price <= filter.maxPrice!;
    return cocokKata && cocokHarga;
  }).toList();
}
