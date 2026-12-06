import 'package:flutter/foundation.dart';

import '../../data/repositories/jadwal_perawatan_repository.dart';
import '../../domain/models/jadwal_perawatan.dart';

/// ViewModel halaman Jadwal.
class JadwalViewModel extends ChangeNotifier {
  final JadwalPerawatanRepository _repository;

  static const List<String> kategori = ['Sayur', 'Buah', 'Bunga', 'Herbal'];

  bool isLoading = false;
  String error = '';

  String _kategoriTerpilih = 'Sayur';

  JadwalViewModel({required JadwalPerawatanRepository repository})
      : _repository = repository;

  /// Kategori yang sedang dipilih pada SegmentedButton.
  String get kategoriTerpilih => _kategoriTerpilih;

  /// Mengganti kategori terpilih dan memberi tahu pendengar.
  void pilihKategori(String kategori) {
    if (_kategoriTerpilih == kategori) return;
    _kategoriTerpilih = kategori;
    notifyListeners();
  }

  /// Jadwal untuk kategori terpilih, sudah diurutkan Senin sampai Minggu.
  List<JadwalPerawatan> get jadwalTersaring =>
      _repository.untukKategori(_kategoriTerpilih);

  /// Memuat ulang data dari repository.
  Future<void> load() async {
    isLoading = true;
    error = '';
    notifyListeners();
    try {
      await _repository.load();
    } catch (e) {
      error = 'Gagal memuat data: $e';
    }
    isLoading = false;
    notifyListeners();
  }
}
