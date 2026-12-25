// Tool penghasil aset visual untuk README: 3 screenshot halaman + frame
// rekaman animasi (GIF) yang dirender langsung dari widget tree asli.
//
// Jalankan:
//   flutter test tool/generate_visuals_test.dart
// Output:
//   build/visuals/screenshot_*.png   (dipakai README)
//   build/visuals/frame_XXX.png      (rangkaian frame rekaman)
//   build/visuals/manifest.txt       (durasi per frame)
//
// Lalu rangkai GIF:
//   python3 tool/assemble_gif.py
//
// Catatan: flutter_tester merender teks dengan font kotak-kotak (Ahem),
// jadi tool ini memuat font nyata sebagai keluarga 'Roboto' (font default
// tema Material 3). Taruh font di tool/fonts/ bila ingin hasil identik;
// tanpa font pun tool tetap jalan (teks tampil sebagai kotak).
@TestOn('vm')
library;

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_kuis/data/repositories/soal_repository.dart';
import 'package:nusa_kuis/main.dart' as app;

const _dir = 'build/visuals';
const _ukuranLayar = Size(390, 844);

int _urutan = 0;
final List<String> _manifest = [];

/// Kandidat lokasi font. `flutter test` mengeksport FLUTTER_ROOT, sehingga
/// tool bisa memuat Roboto & MaterialIcons asli dari cache SDK — hasil
/// rekaman identik dengan render perangkat nyata.
List<String> _jalurRoboto(String cache) => [
      '$cache/Roboto-Regular.ttf',
      '$cache/Roboto-Medium.ttf',
      '$cache/Roboto-Bold.ttf',
      'tool/fonts/LiberationSans-Regular.ttf',
      'tool/fonts/LiberationSans-Bold.ttf',
      '/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf',
      '/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf',
    ];

List<String> _jalurIkon(String cache) => [
      '$cache/MaterialIcons-Regular.otf',
      'tool/fonts/MaterialIcons-Regular.otf',
    ];

Future<void> _muatFont(
    WidgetTester tester, String keluarga, List<String> jalur) async {
  final ada = jalur.where((j) => File(j).existsSync()).toList();
  if (ada.isEmpty) {
    // Bukan fatal — teks/ikon hanya tampil sebagai kotak.
    print('PERINGATAN: font "$keluarga" tidak ditemukan.');
    return;
  }
  final loader = FontLoader(keluarga);
  for (final j in ada) {
    loader.addFont(
        Future.value(ByteData.sublistView(File(j).readAsBytesSync())));
  }
  // CATATAN: load() langsung (tanpa tester.runAsync) — dibungkus runAsync
  // justru deadlock di flutter_tester.
  await loader.load();
}

Future<void> _muatFontNyata(WidgetTester tester) async {
  final root = Platform.environment['FLUTTER_ROOT'];
  final cache =
      root == null ? '' : '$root/bin/cache/artifacts/material_fonts';
  await _muatFont(tester, 'Roboto', _jalurRoboto(cache));
  await _muatFont(tester, 'MaterialIcons', _jalurIkon(cache));
}

/// Menyimpan gambar render tree saat ini.
Future<void> _simpan(WidgetTester tester, String nama,
    {double pixelRatio = 1.0}) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('perekam')));
  await tester.runAsync(() async {
    final gambar = await boundary.toImage(pixelRatio: pixelRatio);
    final data = await gambar.toByteData(format: ui.ImageByteFormat.png);
    File('$_dir/$nama.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

/// Menangkap satu frame rekaman; [durasiMs] adalah jeda pemutaran GIF
/// (mengikuti langkah waktu fake clock yang dipump).
Future<void> _frame(WidgetTester tester, int durasiMs) async {
  final nama = 'frame_${_urutan.toString().padLeft(3, '0')}';
  _urutan++;
  await _simpan(tester, nama);
  _manifest.add('$nama.png $durasiMs');
}

void main() {
  setUpAll(() {
    Directory(_dir).createSync(recursive: true);
  });

  testWidgets('rekam alur NusaKuis: kategori → hero → kuis → hasil',
      (tester) async {
    tester.view.physicalSize = _ukuranLayar;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.reset());
    await _muatFontNyata(tester);

    const repo = SoalRepository();
    final jawaban = [for (final s in repo.ambilSoal('Fakultas')) s.jawabanBenar];

    await tester.pumpWidget(
      const RepaintBoundary(
        key: ValueKey('perekam'),
        child: app.NusaKuisApp(),
      ),
    );
    await tester.pump();

    // ── 1. Halaman kategori ──
    await tester.pump(const Duration(milliseconds: 150));
    await _frame(tester, 150);
    await _simpan(tester, 'screenshot_kategori', pixelRatio: 2);

    // ── 2. Tap kategori → animasi Hero terbang ke halaman kuis ──
    await tester.tap(find.text('Fakultas'));
    await tester.pump();
    for (var i = 0; i < 9; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await _frame(tester, 50);
    }

    // ── 3. Soal 1: bar waktu berjalan beberapa detik ──
    for (var i = 0; i < 7; i++) {
      await tester.pump(const Duration(milliseconds: 250));
      await _frame(tester, 250);
    }

    // ── 4. Jawab benar: kartu berubah hijau + skor 0→10 + umpan balik ──
    await tester.tap(find.byKey(ValueKey('pilihan-${jawaban[0]}')));
    await tester.pump();
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 60));
      await _frame(tester, 60);
    }
    await tester.pump(const Duration(milliseconds: 350));
    await _frame(tester, 120);
    await _simpan(tester, 'screenshot_kuis', pixelRatio: 2);

    // ── 5. Soal berikutnya: warna kartu kembali netral, bar mulai ulang ──
    await tester.tap(find.text('Soal Berikutnya'));
    await tester.pump();
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await _frame(tester, 100);
    }

    // ── 6. Soal 2: waktu berjalan, lalu jawab SALAH (kartu merah) ──
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 250));
      await _frame(tester, 250);
    }
    await tester.tap(find.byKey(ValueKey('pilihan-${(jawaban[1] + 1) % 4}')));
    await tester.pump();
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 60));
      await _frame(tester, 60);
    }

    // ── 7. Soal 3: biarkan waktu habis 15 detik (bar menyusut sampai 0) ──
    await tester.tap(find.text('Soal Berikutnya'));
    await tester.pump();
    // Time-lapse: pump 2 detik tiap frame agar 15 detik habis, tapi GIF
    // hanya memutar 250 ms per frame supaya tetap ringkas.
    for (var i = 0; i < 7; i++) {
      await tester.pump(const Duration(milliseconds: 2000));
      await _frame(tester, 250);
    }
    await tester.pump(const Duration(milliseconds: 1200)); // sisa waktu
    await tester.pump(); // waktu habis → umpan balik muncul
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 150));
      await _frame(tester, 150);
    }

    // ── 8. Soal 4 & 5: jawab cepat dengan benar ──
    await tester.tap(find.text('Soal Berikutnya'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await _frame(tester, 100);
    await tester.tap(find.byKey(ValueKey('pilihan-${jawaban[3]}')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _frame(tester, 100);

    await tester.tap(find.text('Soal Berikutnya'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await _frame(tester, 100);
    await tester.tap(find.byKey(ValueKey('pilihan-${jawaban[4]}')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _frame(tester, 100);

    // ── 9. Lihat hasil: skor menghitung naik 0 → 40 ──
    await tester.tap(find.text('Lihat Hasil'));
    await tester.pump();
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await _frame(tester, 100);
    }
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 150));
      await _frame(tester, 150);
    }
    await tester.pump(const Duration(milliseconds: 400));
    await _simpan(tester, 'screenshot_hasil', pixelRatio: 2);
    await _frame(tester, 200);
    await _frame(tester, 200);

    File('$_dir/manifest.txt').writeAsStringSync(_manifest.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 5)));
}
