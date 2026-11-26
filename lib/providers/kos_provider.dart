import 'package:flutter/foundation.dart';

import '../models/filter.dart';
import '../models/kos.dart';
import '../repositories/kos_repository.dart';

class KosProvider extends ChangeNotifier {
  KosProvider(this._repository);

  final KosRepository _repository;

  List<Kos> _all = <Kos>[];
  KosFilter _filter = const KosFilter();
  bool _loading = false;
  String? _error;
  String? _notice;

  List<Kos> get items => filterKos(_all, _filter);
  int get totalCount => _all.length;
  KosFilter get filter => _filter;
  bool get loading => _loading;
  String? get error => _error;
  String? get notice => _notice;

  Kos? byId(String id) {
    for (final Kos kos in _all) {
      if (kos.id == id) return kos;
    }
    return null;
  }

  void setKeyword(String keyword) {
    _filter = _filter.copyWith(keyword: keyword);
    notifyListeners();
  }

  void setMaxPrice(int? maxPrice) {
    _filter = maxPrice == null
        ? _filter.copyWith(clearMaxPrice: true)
        : _filter.copyWith(maxPrice: maxPrice);
    notifyListeners();
  }

  void clearMessages() {
    _error = null;
    _notice = null;
    notifyListeners();
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _all = await _repository.fetchAll();
    } catch (error) {
      _error = 'Tidak dapat memuat data kos. Periksa koneksi internet '
          'dan konfigurasi Supabase.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> create({
    required String ownerId,
    required String name,
    required String area,
    required String address,
    required int price,
    required int rooms,
    required String description,
  }) async {
    try {
      final bool ok = await _repository.insert(
        Kos(
          id: '',
          ownerId: ownerId,
          name: name.trim(),
          area: area.trim(),
          address: address.trim(),
          price: price,
          rooms: rooms,
          description: description.trim(),
        ),
      );
      if (!ok) {
        _error = 'Kos gagal disimpan.';
        notifyListeners();
        return false;
      }
      _notice = 'Kos berhasil ditambahkan.';
      await load();
      return true;
    } catch (error) {
      _error = 'Kos gagal disimpan. Periksa koneksi dan coba lagi.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> update(Kos kos, {required String ownerId}) async {
    if (!kos.isOwnedBy(ownerId)) {
      _error = 'Ditolak: kos ini bukan milikmu.';
      notifyListeners();
      return false;
    }
    try {
      final bool ok = await _repository.update(kos);
      if (!ok) {
        _error = 'Ditolak oleh RLS: kos ini bukan milikmu.';
        notifyListeners();
        return false;
      }
      _notice = 'Perubahan tersimpan.';
      await load();
      return true;
    } catch (error) {
      _error = 'Perubahan gagal disimpan.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> delete(String id, {required String ownerId}) async {
    final Kos? kos = byId(id);
    if (kos == null || !kos.isOwnedBy(ownerId)) {
      _error = 'Ditolak: kos ini bukan milikmu.';
      notifyListeners();
      return false;
    }
    try {
      final bool ok = await _repository.delete(id);
      if (!ok) {
        _error = 'Ditolak oleh RLS: kos ini bukan milikmu.';
        notifyListeners();
        return false;
      }
      _notice = 'Kos dihapus.';
      await load();
      return true;
    } catch (error) {
      _error = 'Penghapusan gagal.';
      notifyListeners();
      return false;
    }
  }
}
