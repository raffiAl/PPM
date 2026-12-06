import 'package:flutter_test/flutter_test.dart';

import 'package:kebun_rumah/data/repositories/tips_kebun_repository.dart';
import 'package:kebun_rumah/data/services/kebun_rumah_service.dart';
import 'package:kebun_rumah/ui/panduan/panduan_view_model.dart';

void main() {
  group('PanduanViewModel', () {
    late TipsKebunRepository repository;
    late PanduanViewModel viewModel;

    setUp(() async {
      repository = TipsKebunRepository(
        service: KebunRumahService(delay: Duration.zero),
      );
      viewModel = PanduanViewModel(repository: repository);
      await viewModel.load();
    });

    test(
      'load() mengisi daftar tips dan mengembalikan isLoading menjadi false',
      () async {
        expect(viewModel.isLoading, false);
        expect(viewModel.error, '');
        expect(viewModel.tipsTersaring, isNotEmpty);
        // Data contoh memuat 8 tips; kategori Semua menampilkan semuanya.
        expect(viewModel.tipsTersaring.length, 8);
      },
    );

    test('setKataKunci menyaring tips berdasarkan judul', () {
      viewModel.setKataKunci('kutu daun');
      final hasil = viewModel.tipsTersaring;
      expect(hasil, isNotEmpty);
      for (final tips in hasil) {
        final cocokJudul = tips.judul.toLowerCase().contains('kutu daun');
        final cocokRingkasan =
            tips.ringkasan.toLowerCase().contains('kutu daun');
        expect(cocokJudul || cocokRingkasan, isTrue);
      }

      // Kata kunci yang tidak cocok dengan apa pun menghasilkan kosong.
      viewModel.setKataKunci('traktor');
      expect(viewModel.tipsTersaring, isEmpty);
    });

    test('pilihKategori menyaring tips berdasarkan kategori', () {
      viewModel.pilihKategori('Hama');
      final hasil = viewModel.tipsTersaring;
      expect(hasil, isNotEmpty);
      for (final tips in hasil) {
        expect(tips.kategori, 'Hama');
      }

      viewModel.pilihKategori('Panen');
      for (final tips in viewModel.tipsTersaring) {
        expect(tips.kategori, 'Panen');
      }
    });

    test(
      'toggleSimpan menyimpan tips dan filter Tersimpan hanya menampilkannya',
      () {
        expect(viewModel.jumlahTersimpan, 0);

        final idTips = viewModel.tipsTersaring.first.id;
        viewModel.toggleSimpan(idTips);

        expect(viewModel.apakahTersimpan(idTips), isTrue);
        expect(viewModel.jumlahTersimpan, 1);

        viewModel.pilihKategori('Tersimpan');
        final tersimpan = viewModel.tipsTersaring;
        expect(tersimpan.length, 1);
        expect(tersimpan.first.id, idTips);

        // Menyimpan lagi membatalkan penyimpanan.
        viewModel.toggleSimpan(idTips);
        expect(viewModel.apakahTersimpan(idTips), isFalse);
        expect(viewModel.jumlahTersimpan, 0);
      },
    );

    test('load() mengisi error ketika service dibuat dengan simulasiGagal', () async {
      final repositoryGagal = TipsKebunRepository(
        service: KebunRumahService(delay: Duration.zero, simulasiGagal: true),
      );
      final viewModelGagal = PanduanViewModel(repository: repositoryGagal);
      await viewModelGagal.load();

      expect(viewModelGagal.error, isNotEmpty);
      expect(viewModelGagal.isLoading, false);
      expect(viewModelGagal.tipsTersaring, isEmpty);
    });
  });
}
