/// Repository transaksi berbasis memori (in-memory).
///
/// Meniru repository asli (yang nanti bisa diganti database / API)
/// sehingga penggantian lapisan data lebih mudah. Data hilang saat
/// aplikasi di-restart — sesuai ketentuan soal.
library;

import 'package:nusa_kas/domain/models/transaksi.dart';

class TransaksiRepository {
  final List<Transaksi> _transaksi = [];

  /// Mengambil seluruh transaksi (daftar tidak bisa diubah dari luar).
  Future<List<Transaksi>> ambilSemua() async => List.unmodifiable(_transaksi);

  /// Menambahkan transaksi baru.
  Future<void> tambah(Transaksi t) async => _transaksi.add(t);

  /// Menghapus transaksi berdasarkan id.
  Future<void> hapus(String id) async =>
      _transaksi.removeWhere((t) => t.id == id);
}
