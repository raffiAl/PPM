import 'package:flutter/foundation.dart';

import '../../data/repositories/tips_kebun_repository.dart';
import '../../domain/models/tips_kebun.dart';

/// ViewModel halaman Panduan Kebun.
///
/// Seluruh logika pencarian judul, filter kategori, dan penyimpanan tips
/// berada di sini, bukan di widget.
class PanduanViewModel extends ChangeNotifier {
  final TipsKebunRepository _repository;

  static const List<String> daftarKategori = [
    'Semua',
    'Penanaman',
    'Perawatan',
    'Hama',
    'Panen',
    'Tersimpan',
  ];

  bool isLoading = false;
  String error = '';

  String _kataKunci = '';
  String _kategoriTerpilih = 'Semua';
  final Set<String> _idTersimpan = {};

  PanduanViewModel({required TipsKebunRepository repository})
      : _repository = repository;

  /// Kata kunci pencarian saat ini.
  String get kataKunci => _kataKunci;

  /// Mengubah kata kunci pencarian.
  void setKataKunci(String nilai) {
    if (_kataKunci == nilai) return;
    _kataKunci = nilai;
    notifyListeners();
  }

  /// Kategori yang sedang dipilih pada FilterChip.
  String get kategoriTerpilih => _kategoriTerpilih;

  /// Mengganti kategori terpilih.
  void pilihKategori(String kategori) {
    if (_kategoriTerpilih == kategori) return;
    _kategoriTerpilih = kategori;
    notifyListeners();
  }

  /// Apakah tips dengan [id] sudah disimpan.
  bool apakahTersimpan(String id) => _idTersimpan.contains(id);

  /// Menyimpan atau membatalkan penyimpanan tips dengan [id].
  void toggleSimpan(String id) {
    if (_idTersimpan.contains(id)) {
      _idTersimpan.remove(id);
    } else {
      _idTersimpan.add(id);
    }
    notifyListeners();
  }

  /// Jumlah tips yang disimpan.
  int get jumlahTersimpan => _idTersimpan.length;

  /// Tips yang lolos saringan kata kunci dan kategori.
  ///
  /// Kata kunci dicocokkan dengan judul atau ringkasan tanpa membedakan
  /// huruf besar dan kecil. Kategori `Tersimpan` hanya menampilkan tips yang
  /// ditandai simpan.
  List<TipsKebun> get tipsTersaring {
    return _repository.semua.where((tips) {
      final cocokKata = _kataKunci.isEmpty ||
          tips.judul.toLowerCase().contains(_kataKunci.toLowerCase()) ||
          tips.ringkasan.toLowerCase().contains(_kataKunci.toLowerCase());
      final cocokKategori = _kategoriTerpilih == 'Semua' ||
          (_kategoriTerpilih == 'Tersimpan'
              ? _idTersimpan.contains(tips.id)
              : tips.kategori == _kategoriTerpilih);
      return cocokKata && cocokKategori;
    }).toList();
  }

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
