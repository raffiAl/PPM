/// Unit test untuk [KasCalculator].
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:nusa_kas/domain/kas_calculator.dart';
import 'package:nusa_kas/domain/models/transaksi.dart';

/// Membuat transaksi uji dengan data default.
Transaksi buat({
  required int nominal,
  JenisTransaksi jenis = JenisTransaksi.pemasukan,
  String keterangan = 'transaksi uji',
}) =>
    Transaksi(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      keterangan: keterangan,
      nominal: nominal,
      jenis: jenis,
      tanggal: DateTime(2026, 1, 15),
    );

void main() {
  group('KasCalculator - perhitungan total & saldo', () {
    test('1. saldo daftar kosong bernilai 0', () {
      expect(KasCalculator.hitungSaldo(const []), 0);
    });

    test('2. total pemasukan daftar kosong bernilai 0', () {
      expect(KasCalculator.totalPemasukan(const []), 0);
    });

    test('3. total pengeluaran daftar kosong bernilai 0', () {
      expect(KasCalculator.totalPengeluaran(const []), 0);
    });

    test('4. jumlah total pemasukan 10000 + 25000 = 35000', () {
      final daftar = [
        buat(nominal: 10000),
        buat(nominal: 25000),
      ];
      expect(KasCalculator.totalPemasukan(daftar), 35000);
    });

    test('5. jumlah total pengeluaran 5000 + 7000 = 12000', () {
      final daftar = [
        buat(nominal: 5000, jenis: JenisTransaksi.pengeluaran),
        buat(nominal: 7000, jenis: JenisTransaksi.pengeluaran),
      ];
      expect(KasCalculator.totalPengeluaran(daftar), 12000);
    });

    test('6. saldo campuran: 50000 pemasukan, 20000 pengeluaran = 30000', () {
      final daftar = [
        buat(nominal: 50000),
        buat(nominal: 20000, jenis: JenisTransaksi.pengeluaran),
      ];
      expect(KasCalculator.hitungSaldo(daftar), 30000);
    });

    test('7. saldo hanya pengeluaran (kalkulasi murni) bernilai negatif', () {
      final daftar = [
        buat(nominal: 15000, jenis: JenisTransaksi.pengeluaran),
      ];
      expect(KasCalculator.hitungSaldo(daftar), -15000);
    });
  });

  group('KasCalculator - validasiNominal', () {
    test('8. nominal kosong / spasi saja ditolak', () {
      expect(KasCalculator.validasiNominal(''), 'Nominal wajib diisi');
      expect(KasCalculator.validasiNominal('   '), 'Nominal wajib diisi');
    });

    test('9. nominal null ditolak', () {
      expect(KasCalculator.validasiNominal(null), 'Nominal wajib diisi');
    });

    test('10. nominal nol ditolak', () {
      expect(KasCalculator.validasiNominal('0'), 'Nominal harus lebih dari 0');
    });

    test('11. nominal negatif ditolak', () {
      expect(
        KasCalculator.validasiNominal('-5000'),
        'Nominal harus lebih dari 0',
      );
    });

    test('12. nominal bukan angka bulat ditolak', () {
      expect(KasCalculator.validasiNominal('abc'), 'Nominal harus berupa angka');
      expect(KasCalculator.validasiNominal('12.5'), 'Nominal harus berupa angka');
    });

    test('13. nominal angka bulat positif lolos validasi', () {
      expect(KasCalculator.validasiNominal('15000'), isNull);
    });
  });

  group('KasCalculator - validasiTambah', () {
    test('14. pengeluaran melebihi saldo ditolak', () {
      final daftar = [buat(nominal: 50000)];
      final baru = buat(nominal: 50001, jenis: JenisTransaksi.pengeluaran);
      expect(
        KasCalculator.validasiTambah(daftar, baru),
        'Pengeluaran melebihi saldo saat ini',
      );
    });

    test('15. pengeluaran TEPAT sama dengan saldo BOLEH (nilai batas)', () {
      final daftar = [buat(nominal: 50000)];
      final baru = buat(nominal: 50000, jenis: JenisTransaksi.pengeluaran);
      expect(KasCalculator.validasiTambah(daftar, baru), isNull);
    });

    test('16. pemasukan saat saldo 0 boleh', () {
      final daftar = <Transaksi>[];
      final baru = buat(nominal: 10000);
      expect(KasCalculator.validasiTambah(daftar, baru), isNull);
    });
  });
}
