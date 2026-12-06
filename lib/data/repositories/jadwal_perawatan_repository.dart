import '../../domain/models/jadwal_perawatan.dart';
import '../services/kebun_rumah_service.dart';

/// Repository data utama: jadwal perawatan tanaman.
///
/// Repository hanya berbicara dengan [KebunRumahService]; ViewModel hanya
/// berbicara dengan repository ini.
class JadwalPerawatanRepository {
  final KebunRumahService _service;

  List<JadwalPerawatan> _semua = [];

  JadwalPerawatanRepository({required KebunRumahService service})
      : _service = service;

  /// Mengambil data dari service dan menyimpannya di memori.
  Future<void> load() async {
    _semua = await _service.ambilJadwal();
  }

  /// Semua jadwal yang sudah dimuat.
  List<JadwalPerawatan> get semua => List.unmodifiable(_semua);

  /// Jadwal untuk [hari] tertentu, misalnya `Senin`.
  List<JadwalPerawatan> untukHari(String hari) {
    return _semua.where((jadwal) => jadwal.hari == hari).toList();
  }

  /// Jadwal untuk [kategori] tertentu, diurutkan Senin sampai Minggu.
  List<JadwalPerawatan> untukKategori(String kategori) {
    const urutanHari = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    final hasil = _semua.where((jadwal) => jadwal.kategori == kategori).toList();
    hasil.sort((a, b) => urutanHari.indexOf(a.hari).compareTo(
          urutanHari.indexOf(b.hari),
        ));
    return hasil;
  }
}
