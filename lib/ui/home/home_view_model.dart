import 'package:flutter/foundation.dart';

import '../../data/repositories/jadwal_perawatan_repository.dart';
import '../../data/repositories/tugas_kebun_repository.dart';
import '../../domain/models/jadwal_perawatan.dart';
import '../../domain/models/tugas_kebun.dart';

/// ViewModel halaman Beranda.
///
/// Menggabungkan data dari [JadwalPerawatanRepository] (jadwal hari ini) dan
/// [TugasKebunRepository] (tugas yang belum selesai). Mendaftarkan listener
/// ke `TugasKebunRepository` sehingga daftar tugasnya selalu mutakhir setiap
/// ada tugas dicentang di tab Checklist.
class HomeViewModel extends ChangeNotifier {
  final JadwalPerawatanRepository _jadwalRepository;
  final TugasKebunRepository _tugasRepository;

  bool isLoading = false;
  String error = '';

  HomeViewModel({
    required JadwalPerawatanRepository jadwalRepository,
    required TugasKebunRepository tugasRepository,
  })  : _jadwalRepository = jadwalRepository,
        _tugasRepository = tugasRepository {
    _tugasRepository.addListener(_saatTugasBerubah);
  }

  /// Nama hari ini dalam bahasa Indonesia.
  String get hariIni {
    const namaHari = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    return namaHari[DateTime.now().weekday - 1];
  }

  /// Jadwal perawatan untuk hari ini.
  List<JadwalPerawatan> get jadwalHariIni =>
      _jadwalRepository.untukHari(hariIni);

  /// Tugas kebun yang belum selesai.
  List<TugasKebun> get tugasBelumSelesai => _tugasRepository.belumSelesai;

  /// Jumlah tugas yang belum selesai.
  int get jumlahTugasBelumSelesai => _tugasRepository.jumlahBelumSelesai;

  /// Memuat ulang data dari kedua repository.
  Future<void> load() async {
    isLoading = true;
    error = '';
    notifyListeners();
    try {
      await _jadwalRepository.load();
      await _tugasRepository.load();
    } catch (e) {
      error = 'Gagal memuat data: $e';
    }
    isLoading = false;
    notifyListeners();
  }

  /// Dipanggil setiap kali data tugas di repository berubah.
  void _saatTugasBerubah() {
    notifyListeners();
  }

  @override
  void dispose() {
    _tugasRepository.removeListener(_saatTugasBerubah);
    super.dispose();
  }
}
