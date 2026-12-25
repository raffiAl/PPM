import 'package:flutter/foundation.dart';

import '../../data/repositories/soal_repository.dart';
import '../../domain/models/soal.dart';

/// Status jawaban untuk soal yang sedang aktif.
enum StatusJawab { belum, benar, salah, habis }

/// ViewModel satu sesi kuis: soal aktif, skor, dan status jawaban.
/// Setiap perubahan memanggil [notifyListeners] sehingga layar cukup
/// mendengarkan lewat AnimatedBuilder/ListenableBuilder.
class KuisViewModel extends ChangeNotifier {
  KuisViewModel({
    required String kategori,
    SoalRepository repository = const SoalRepository(),
  }) : soal = repository.ambilSoal(kategori);

  /// Seluruh soal kategori ini (5 soal).
  final List<Soal> soal;

  int indeks = 0;
  int skor = 0;
  int jumlahBenar = 0;

  /// Indeks pilihan yang diketuk pengguna (null bila belum/waktu habis).
  int? terpilih;
  StatusJawab status = StatusJawab.belum;

  Soal get soalAktif => soal[indeks];
  bool get sudahMenjawab => status != StatusJawab.belum;
  bool get soalTerakhir => indeks == soal.length - 1;

  /// Mencatat jawaban pengguna dan menaikkan skor bila benar.
  void jawab(int pilihan) {
    if (sudahMenjawab) return;
    terpilih = pilihan;
    if (pilihan == soalAktif.jawabanBenar) {
      status = StatusJawab.benar;
      skor += 10;
      jumlahBenar++;
    } else {
      status = StatusJawab.salah;
    }
    notifyListeners();
  }

  /// Waktu 15 detik habis tanpa jawaban — dihitung salah tanpa penambahan skor.
  void waktuHabis() {
    if (sudahMenjawab) return;
    status = StatusJawab.habis;
    notifyListeners();
  }

  /// Lanjut ke soal berikutnya dan reset status jawaban.
  void soalBerikutnya() {
    if (!sudahMenjawab || soalTerakhir) return;
    indeks++;
    terpilih = null;
    status = StatusJawab.belum;
    notifyListeners();
  }
}
