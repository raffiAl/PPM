import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kebun_rumah/app.dart';
import 'package:kebun_rumah/config/dependencies.dart';

void main() {
  testWidgets('aplikasi terbuka, empat tab bisa dipakai, checklist dan panduan bekerja', (tester) async {
    // Permukaan tinggi agar seluruh isi ListView terbangun (tidak terpotong
    // lipatan layar) dan semua teks bisa ditemukan.
    await tester.binding.setSurfaceSize(const Size(480, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(buildDependencies(child: const App()));

    // Tunggu semua data contoh (delay 700 ms) selesai dimuat.
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // Beranda tampil dengan judul dan bagian-bagiannya.
    expect(find.text('Kebun Rumah'), findsOneWidget);
    expect(find.text('Perawatan hari ini'), findsOneWidget);
    expect(find.text('Tugas belum selesai (5)'), findsOneWidget);

    // Empat tab ada di NavigationBar.
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Jadwal'), findsOneWidget);
    expect(find.text('Checklist'), findsOneWidget);
    expect(find.text('Panduan'), findsOneWidget);

    // Buka tab Jadwal.
    await tester.tap(find.text('Jadwal'));
    await tester.pumpAndSettle();
    expect(find.text('Jadwal Perawatan'), findsOneWidget);
    expect(find.text('Sayur'), findsWidgets);
    expect(find.text('Herbal'), findsWidgets);

    // Ganti segmen ke Bunga.
    await tester.tap(find.text('Bunga'));
    await tester.pumpAndSettle();
    expect(find.text('Melati Putih'), findsOneWidget);

    // Buka tab Checklist.
    await tester.tap(find.text('Checklist'));
    await tester.pumpAndSettle();
    expect(find.text('Checklist Tugas Kebun'), findsOneWidget);
    expect(find.text('Belum selesai (5)'), findsOneWidget);
    expect(find.text('Selesai (3)'), findsOneWidget);

    // Centang tugas pertama: berpindah ke bagian Selesai.
    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pumpAndSettle();
    expect(find.text('Belum selesai (4)'), findsOneWidget);
    expect(find.text('Selesai (4)'), findsOneWidget);

    // Kembali ke Beranda: daftar tugas ikut berkurang tanpa muat ulang.
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    expect(find.text('Tugas belum selesai (4)'), findsOneWidget);

    // Buka tab Panduan dan cari.
    await tester.tap(find.text('Panduan'));
    await tester.pumpAndSettle();
    expect(find.text('Panduan Kebun'), findsOneWidget);
    expect(find.text('Cara mencegah kutu daun secara alami'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'kutu daun');
    await tester.pumpAndSettle();
    expect(
      find.text('Memilih media tanam yang gembur untuk sayur'),
      findsNothing,
    );
    expect(find.text('Cara mencegah kutu daun secara alami'), findsOneWidget);

    // Filter kategori Tersimpan kosong sebelum ada yang disimpan.
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tersimpan (0)'));
    await tester.pumpAndSettle();
    expect(
      find.text('Tidak ada tips yang cocok dengan pencarian atau filter.'),
      findsOneWidget,
    );
  });
}
