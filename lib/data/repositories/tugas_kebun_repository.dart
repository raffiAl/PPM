import 'package:flutter/foundation.dart';

import '../../domain/models/tugas_kebun.dart';
import '../services/kebun_rumah_service.dart';

/// Repository data aksi: tugas kebun.
///
/// Merupakan [ChangeNotifier] sehingga Beranda dan badge pada tab Checklist
/// langsung diperbarui setiap kali status tugas berubah, tanpa perlu memuat
/// ulang halaman.
class TugasKebunRepository extends ChangeNotifier {
  final KebunRumahService _service;

  List<TugasKebun> _semua = [];

  TugasKebunRepository({required KebunRumahService service})
      : _service = service;

  /// Mengambil data dari service, menyimpannya, lalu memberi tahu pendengar.
  Future<void> load() async {
    _semua = await _service.ambilTugas();
    notifyListeners();
  }

  /// Membalik status selesai tugas dengan [id] memakai `copyWith()`.
  void toggle(String id) {
    final baru = <TugasKebun>[];
    for (final tugas in _semua) {
      if (tugas.id == id) {
        baru.add(tugas.copyWith(selesai: !tugas.selesai));
      } else {
        baru.add(tugas);
      }
    }
    _semua = baru;
    notifyListeners();
  }

  /// Semua tugas.
  List<TugasKebun> get semua => List.unmodifiable(_semua);

  /// Tugas yang belum selesai.
  List<TugasKebun> get belumSelesai =>
      _semua.where((tugas) => !tugas.selesai).toList();

  /// Tugas yang sudah selesai.
  List<TugasKebun> get selesai =>
      _semua.where((tugas) => tugas.selesai).toList();

  /// Jumlah tugas yang belum selesai.
  int get jumlahBelumSelesai => belumSelesai.length;
}
