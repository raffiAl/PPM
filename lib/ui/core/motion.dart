import 'package:flutter/material.dart';

/// Satu-satunya sumber durasi dan kurva animasi di seluruh aplikasi.
///
/// Semua widget animasi wajib mengambil nilai dari sini supaya ritme
/// aplikasi konsisten dan mudah diatur ulang dari satu tempat. Durasi
/// dekoratif otomatis menjadi [Duration.zero] ketika pengguna menonaktifkan
/// animasi sistem (`MediaQuery.disableAnimationsOf(context) == true`)
/// — kebutuhan aksesibilitas "reduce motion".
class Motion {
  Motion._();

  // ── Durasi animasi dekoratif ──

  /// Perubahan warna kartu pilihan jawaban (idle → hijau/merah).
  static const Duration pilihanJawaban = Duration(milliseconds: 350);

  /// Pergantian angka skor di AnimatedSwitcher.
  static const Duration gantiSkor = Duration(milliseconds: 300);

  /// Munculnya blok umpan balik + tombol lanjut setelah menjawab.
  static const Duration umpanBalik = Duration(milliseconds: 300);

  /// Angka skor akhir menghitung naik dari 0 di Hasil Screen.
  static const Duration hitungSkor = Duration(milliseconds: 1200);

  // ── Kurva ──
  static const Curve kurvaPilihan = Curves.easeOutCubic;
  static const Curve kurvaSkor = Curves.easeOutCubic;
  static const Curve kurvaUmpanBalik = Curves.easeOutCubic;
  static const Curve kurvaHitung = Curves.easeOutCubic;

  // ── Timer permainan (bukan animasi dekoratif) ──

  /// Batas waktu menjawab satu soal. Ini timer permainan, bukan hiasan:
  /// jika dinolkan kuis tidak bisa dimainkan, sehingga TIDAK dipengaruhi
  /// setelan "disable animations" (lihat [durasi]).
  static const Duration waktuJawab = Duration(seconds: 15);

  /// Mengembalikan [durasi] apa adanya, atau [Duration.zero] ketika
  /// animasi sistem dimatikan oleh pengguna.
  static Duration durasi(BuildContext context, Duration durasi) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : durasi;
  }
}
