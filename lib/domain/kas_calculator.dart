/// Utilitas perhitungan dan validasi kas.
///
/// Kelas ini murni (static, tanpa state, tidak bergantung pada Flutter UI)
/// sehingga mudah diuji dengan unit test.
library;

import 'package:nusa_kas/domain/models/transaksi.dart';

class KasCalculator {
  /// Mencegah instansiasi karena semua method static.
  KasCalculator._();

  /// Menjumlahkan seluruh nominal pemasukan.
  static int totalPemasukan(List<Transaksi> transaksi) => transaksi
      .where((t) => t.jenis == JenisTransaksi.pemasukan)
      .fold(0, (total, t) => total + t.nominal);

  /// Menjumlahkan seluruh nominal pengeluaran.
  static int totalPengeluaran(List<Transaksi> transaksi) => transaksi
      .where((t) => t.jenis == JenisTransaksi.pengeluaran)
      .fold(0, (total, t) => total + t.nominal);

  /// Saldo = total pemasukan - total pengeluaran.
  static int hitungSaldo(List<Transaksi> transaksi) =>
      totalPemasukan(transaksi) - totalPengeluaran(transaksi);

  /// Validasi input nominal dari TextField (belum diparse).
  ///
  /// null = valid, String = pesan error.
  static String? validasiNominal(String? input) {
    final bersih = input?.trim() ?? '';
    if (bersih.isEmpty) return 'Nominal wajib diisi';

    final nominal = int.tryParse(bersih);
    if (nominal == null) return 'Nominal harus berupa angka';
    if (nominal <= 0) return 'Nominal harus lebih dari 0';

    return null;
  }

  /// Validasi apakah transaksi baru boleh ditambahkan.
  ///
  /// null = transaksi boleh ditambah, String = pesan error.
  static String? validasiTambah(List<Transaksi> transaksi, Transaksi baru) {
    if (baru.nominal <= 0) return 'Nominal harus lebih dari 0';

    if (baru.jenis == JenisTransaksi.pengeluaran &&
        baru.nominal > hitungSaldo(transaksi)) {
      return 'Pengeluaran melebihi saldo saat ini';
    }

    return null;
  }
}
