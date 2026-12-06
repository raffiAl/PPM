import 'package:flutter/foundation.dart';

import '../../data/repositories/tugas_kebun_repository.dart';
import '../../domain/models/tugas_kebun.dart';

/// ViewModel halaman Checklist.
///
/// Status tugas sebenarnya disimpan di [TugasKebunRepository]; ViewModel ini
/// hanya meneruskan perintah dan menangani keadaan loading serta error.
/// ViewModel mendengarkan repository sehingga setiap perubahan status tugas
/// langsung terlihat di halaman.
class ChecklistViewModel extends ChangeNotifier {
  final TugasKebunRepository _repository;

  bool isLoading = false;
  String error = '';

  ChecklistViewModel({required TugasKebunRepository repository})
      : _repository = repository {
    _repository.addListener(_saatRepositoryBerubah);
  }

  /// Tugas yang belum selesai.
  List<TugasKebun> get belumSelesai => _repository.belumSelesai;

  /// Tugas yang sudah selesai.
  List<TugasKebun> get selesai => _repository.selesai;

  /// Jumlah tugas yang belum selesai.
  int get jumlahBelumSelesai => _repository.jumlahBelumSelesai;

  /// Membalik status selesai sebuah tugas di repository.
  void toggle(TugasKebun tugas) {
    _repository.toggle(tugas.id);
  }

  /// Dipanggil setiap kali data di repository berubah.
  void _saatRepositoryBerubah() {
    notifyListeners();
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

  @override
  void dispose() {
    _repository.removeListener(_saatRepositoryBerubah);
    super.dispose();
  }
}
