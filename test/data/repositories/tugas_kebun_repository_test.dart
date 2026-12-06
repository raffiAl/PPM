import 'package:flutter_test/flutter_test.dart';

import 'package:kebun_rumah/data/repositories/tugas_kebun_repository.dart';
import 'package:kebun_rumah/data/services/kebun_rumah_service.dart';

void main() {
  group('TugasKebunRepository', () {
    test(
      'toggle memicu notifyListeners dan memindahkan item ke daftar selesai',
      () async {
        final repository = TugasKebunRepository(
          service: KebunRumahService(delay: Duration.zero),
        );
        await repository.load();

        expect(repository.belumSelesai.length, 5);
        expect(repository.selesai.length, 3);

        var jumlahNotifikasi = 0;
        void pendengar() => jumlahNotifikasi++;
        repository.addListener(pendengar);

        final idTugas = repository.belumSelesai.first.id;
        repository.toggle(idTugas);

        expect(jumlahNotifikasi, 1, reason: 'toggle harus memicu notifyListeners');
        expect(repository.belumSelesai.length, 4);
        expect(repository.selesai.length, 4);
        expect(repository.selesai.map((t) => t.id), contains(idTugas));
        expect(repository.jumlahBelumSelesai, 4);

        // Menoggle kembali mengembalikan item ke belum selesai.
        repository.toggle(idTugas);
        expect(jumlahNotifikasi, 2);
        expect(repository.belumSelesai.length, 5);
        expect(repository.selesai.length, 3);

        repository.removeListener(pendengar);
      },
    );

    test('load memicu notifyListeners', () async {
      final repository = TugasKebunRepository(
        service: KebunRumahService(delay: Duration.zero),
      );

      var jumlahNotifikasi = 0;
      void pendengar() => jumlahNotifikasi++;
      repository.addListener(pendengar);

      await repository.load();

      expect(jumlahNotifikasi, 1, reason: 'load harus memicu notifyListeners');
      expect(repository.semua.length, 8);

      repository.removeListener(pendengar);
    });
  });
}
