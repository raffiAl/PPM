/// ViewModel kas — jembatan satu-satunya antara UI dan lapisan data.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:nusa_kas/data/repositories/transaksi_repository.dart';
import 'package:nusa_kas/domain/kas_calculator.dart';
import 'package:nusa_kas/domain/models/transaksi.dart';

/// Menyimpan state aplikasi kas dan memberi tahu UI lewat [notifyListeners].
class KasViewModel extends ChangeNotifier {
  final TransaksiRepository _repository;

  /// Cache lokal daftar transaksi, selalu sinkron dengan repository.
  List<Transaksi> _transaksi = const <Transaksi>[];

  KasViewModel({TransaksiRepository? repository})
      : _repository = repository ?? TransaksiRepository() {
    unawaited(_sinkronkan());
  }

  /// Daftar transaksi saat ini.
  List<Transaksi> get transaksi => _transaksi;

  /// Saldo saat ini (pemasukan - pengeluaran).
  int get saldo => KasCalculator.hitungSaldo(_transaksi);

  /// Total pemasukan saat ini.
  int get totalPemasukan => KasCalculator.totalPemasukan(_transaksi);

  /// Total pengeluaran saat ini.
  int get totalPengeluaran => KasCalculator.totalPengeluaran(_transaksi);

  /// Menambah transaksi baru setelah validasi.
  ///
  /// null = berhasil, String = pesan error.
  Future<String?> tambahTransaksi({
    required String keterangan,
    required int nominal,
    required JenisTransaksi jenis,
  }) async {
    if (keterangan.trim().isEmpty) return 'Keterangan wajib diisi';

    final baru = Transaksi(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      keterangan: keterangan.trim(),
      nominal: nominal,
      jenis: jenis,
      tanggal: DateTime.now(),
    );

    final daftarSaatIni = await _repository.ambilSemua();
    final error = KasCalculator.validasiTambah(daftarSaatIni, baru);
    if (error != null) return error;

    await _repository.tambah(baru);
    await _sinkronkan();
    notifyListeners();
    return null;
  }

  /// Menghapus transaksi berdasarkan id.
  Future<void> hapusTransaksi(String id) async {
    await _repository.hapus(id);
    await _sinkronkan();
    notifyListeners();
  }

  /// Memuat ulang cache dari repository.
  Future<void> _sinkronkan() async {
    _transaksi = await _repository.ambilSemua();
  }
}
