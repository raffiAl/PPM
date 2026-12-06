import 'package:flutter_test/flutter_test.dart';

import 'package:kebun_rumah/domain/models/jadwal_perawatan.dart';
import 'package:kebun_rumah/domain/models/tips_kebun.dart';
import 'package:kebun_rumah/domain/models/tugas_kebun.dart';

void main() {
  group('JadwalPerawatan', () {
    test('fromJson membaca semua field dengan benar', () {
      final jadwal = JadwalPerawatan.fromJson(const {
        'id': 'j01',
        'namaTanaman': 'Tomat Cherry',
        'kategori': 'Sayur',
        'hari': 'Senin',
        'kegiatan': 'Menyiram pagi',
        'jam': '06.30',
        'catatan': 'Siram di pangkal batang.',
      });

      expect(jadwal.id, 'j01');
      expect(jadwal.namaTanaman, 'Tomat Cherry');
      expect(jadwal.kategori, 'Sayur');
      expect(jadwal.hari, 'Senin');
      expect(jadwal.kegiatan, 'Menyiram pagi');
      expect(jadwal.jam, '06.30');
      expect(jadwal.catatan, 'Siram di pangkal batang.');
    });
  });

  group('TugasKebun', () {
    test('fromJson membaca semua field dengan benar', () {
      final tugas = TugasKebun.fromJson(const {
        'id': 't01',
        'judul': 'Menyiram semua pot sayur',
        'prioritas': 'Tinggi',
        'hari': 'Senin',
        'selesai': false,
      });

      expect(tugas.id, 't01');
      expect(tugas.judul, 'Menyiram semua pot sayur');
      expect(tugas.prioritas, 'Tinggi');
      expect(tugas.hari, 'Senin');
      expect(tugas.selesai, isFalse);
    });

    test('copyWith mengubah sebagian field dan mempertahankan sisanya', () {
      const tugas = TugasKebun(
        id: 't01',
        judul: 'Menyiram semua pot sayur',
        prioritas: 'Tinggi',
        hari: 'Senin',
        selesai: false,
      );

      final diubah = tugas.copyWith(selesai: true);

      expect(diubah.id, 't01');
      expect(diubah.judul, 'Menyiram semua pot sayur');
      expect(diubah.prioritas, 'Tinggi');
      expect(diubah.hari, 'Senin');
      expect(diubah.selesai, isTrue);

      // Objek asli tidak berubah.
      expect(tugas.selesai, isFalse);
    });
  });

  group('TipsKebun', () {
    test('fromJson membaca semua field dengan benar', () {
      final tips = TipsKebun.fromJson(const {
        'id': 's01',
        'judul': 'Cara mencegah kutu daun secara alami',
        'ringkasan': 'Gunakan semprotan air sabun.',
        'isi': 'Campurkan 1 sendok teh sabun cuci piring.',
        'kategori': 'Hama',
        'tanggal': '2026-11-02',
        'estimasiMenit': 5,
      });

      expect(tips.id, 's01');
      expect(tips.judul, 'Cara mencegah kutu daun secara alami');
      expect(tips.ringkasan, 'Gunakan semprotan air sabun.');
      expect(tips.isi, 'Campurkan 1 sendok teh sabun cuci piring.');
      expect(tips.kategori, 'Hama');
      expect(tips.tanggal, '2026-11-02');
      expect(tips.estimasiMenit, 5);
    });
  });
}
