import 'package:flutter/foundation.dart';

import '../../data/repositories/menu_repository.dart';
import '../../domain/models/menu_item.dart';

/// ViewModel sederhana (ChangeNotifier) untuk Menu Screen.
///
/// Bertanggung jawab atas:
/// - mengambil data dari [MenuRepository] (sekaligus saat konstruksi),
/// - menyimpan filter kategori yang aktif,
/// - menyediakan daftar menu yang sudah difilter.
class MenuViewModel extends ChangeNotifier {
  MenuViewModel({MenuRepository repository = const MenuRepository()})
      : _repository = repository,
        _semuaMenu = repository.ambilSemuaMenu();

  final MenuRepository _repository;

  String _kategoriAktif = 'Semua';
  final List<MenuItem> _semuaMenu;

  String get kategoriAktif => _kategoriAktif;
  List<String> get kategori => _repository.ambilKategori();

  /// Menu hasil filter kategori (list baru, tidak bisa dimutasi dari luar).
  List<MenuItem> get menuTerfilter {
    if (_kategoriAktif == 'Semua') return List.unmodifiable(_semuaMenu);
    return List.unmodifiable(
        _semuaMenu.where((m) => m.kategori == _kategoriAktif));
  }

  /// Item pertama hasil filter — dipakai sebagai menu terpilih default
  /// pada layout tablet agar panel detail tidak pernah kosong.
  MenuItem? get menuPertama =>
      menuTerfilter.isEmpty ? null : menuTerfilter.first;

  /// Mengganti filter kategori lalu memberi tahu pendengar (listener).
  void pilihKategori(String kategori) {
    if (_kategoriAktif == kategori) return;
    _kategoriAktif = kategori;
    notifyListeners();
  }
}
