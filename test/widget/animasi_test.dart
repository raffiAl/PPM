import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderDecoratedBox;
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_kuis/data/repositories/soal_repository.dart';
import 'package:nusa_kuis/main.dart' as app;
import 'package:nusa_kuis/ui/core/motion.dart';
import 'package:nusa_kuis/ui/hasil/hasil_screen.dart';
import 'package:nusa_kuis/ui/kategori/kategori_screen.dart';
import 'package:nusa_kuis/ui/kuis/kuis_screen.dart';
import 'package:nusa_kuis/ui/kuis/kuis_view_model.dart';
import 'package:nusa_kuis/ui/kuis/widgets/pilihan_jawaban.dart';

/// Membangun aplikasi penuh agar widget test menguji aplikasi persis
/// seperti yang dijalankan pengguna.
Widget buatApp() => const app.NusaKuisApp();

const ukuranHP = Size(390, 844);

void aturLayar(WidgetTester tester) {
  tester.view.physicalSize = ukuranHP;
  tester.view.devicePixelRatio = 1.0;
}

/// Indeks jawaban benar soal ke-[urutan] kategori Fakultas
/// (data repository konstan, urutan sama dengan yang dipakai layar).
int jawabanBenar(int urutan) =>
    const SoalRepository().ambilSoal('Fakultas')[urutan].jawabanBenar;

/// Membaca warna kartu pilihan hasil render saat ini (termasuk nilai
/// interpolasi di TENGAH animasi AnimatedContainer).
Color warnaKartu(WidgetTester tester, int index) {
  final box = tester.renderObject<RenderDecoratedBox>(
    find
        .descendant(
          of: find.byKey(ValueKey('pilihan-$index')),
          matching: find.byType(DecoratedBox),
        )
        .first,
  );
  return (box.decoration as BoxDecoration).color!;
}

/// Lebar relatif bar waktu (1.0 = penuh) dari widget terpasang saat ini.
double lebarBar(WidgetTester tester) =>
    tester.widget<FractionallySizedBox>(
        find.byKey(const ValueKey('bar-waktu-isi'))).widthFactor!;

/// Masuk ke halaman kuis kategori Fakultas dan tunggu transisi rute
/// (450 ms pada Flutter 3.50) selesai. TIDAK memakai pumpAndSettle karena
/// bar waktu terus menjadwalkan frame selama 15 detik (pumpAndSettle akan
/// mempercepat waktu sampai habis).
Future<void> masukKuis(WidgetTester tester) async {
  await tester.pumpWidget(buatApp());
  await tester.pump();
  await tester.tap(find.text('Fakultas'));
  await tester.pump(); // frame tanpa durasi: memproses onTap dulu
  await tester.pump(const Duration(milliseconds: 500)); // transisi selesai
}

void main() {
  group('unit: data & model', () {
    test('repository: 3 kategori, 5 soal per kategori, jawaban valid', () {
      const repo = SoalRepository();
      final kategori = repo.ambilKategori();
      expect(kategori, ['Fakultas', 'Fasilitas', 'Sejarah']);
      for (final k in kategori) {
        final soal = repo.ambilSoal(k);
        expect(soal.length, 5, reason: 'kategori $k');
        for (final s in soal) {
          expect(s.kategori, k);
          expect(s.pilihan.length, 4);
          expect(s.jawabanBenar, inInclusiveRange(0, 3));
        }
      }
      expect(repo.ambilSoal('Tidak Ada'), isEmpty);
    });

    test('KuisViewModel: skor benar/salah, waktu habis, soal berikutnya', () {
      final vm = KuisViewModel(kategori: 'Sejarah');
      expect(vm.soal.length, 5);

      // Jawab benar → +10 poin.
      vm.jawab(vm.soalAktif.jawabanBenar);
      expect(vm.status, StatusJawab.benar);
      expect(vm.skor, 10);
      expect(vm.jumlahBenar, 1);

      // Jawaban kedua setelah lanjut soal: pasti salah.
      vm.soalBerikutnya();
      expect(vm.status, StatusJawab.belum);
      vm.jawab((vm.soalAktif.jawabanBenar + 1) % 4);
      expect(vm.status, StatusJawab.salah);
      expect(vm.skor, 10, reason: 'skor tidak bertambah saat salah');

      // Waktu habis → status habis; jawaban setelahnya diabaikan.
      vm.soalBerikutnya();
      vm.waktuHabis();
      expect(vm.status, StatusJawab.habis);
      vm.jawab(0);
      expect(vm.status, StatusJawab.habis, reason: 'jawaban terlambat diabaikan');

      // Menjawab dua kali pada soal yang sama diabaikan.
      expect(vm.soalTerakhir, isFalse);
    });
  });

  group('widget: animasi', () {
    testWidgets('KategoriScreen: 3 kategori tampil, tiap ikon dibungkus Hero',
        (tester) async {
      aturLayar(tester);
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(buatApp());
      await tester.pump();

      expect(find.text('Fakultas'), findsOneWidget);
      expect(find.text('Fasilitas'), findsOneWidget);
      expect(find.text('Sejarah'), findsOneWidget);
      expect(find.byType(Hero), findsNWidgets(3));
    });

    testWidgets('tap kategori: Hero terbang, transisi rute dicek di tengah',
        (tester) async {
      aturLayar(tester);
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(buatApp());
      await tester.pump();
      await tester.tap(find.text('Fakultas'));
      await tester.pump();

      // Tengah transisi (200 dari 450 ms): kedua rute masih ada berdampingan.
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(KategoriScreen), findsOneWidget);
      expect(find.byType(KuisScreen), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(KuisScreen), findsOneWidget);
      // Rute bawah sudah offstage — finder default melewatinya.
      expect(find.byType(KategoriScreen), findsNothing);
      // Hero tujuan ada di header kuis.
      expect(find.byType(Hero), findsOneWidget);
      expect(find.text('Soal 1 dari 5'), findsOneWidget);
    });

    testWidgets('jawab benar: warna kartu berubah di TENGAH animasi lalu hijau',
        (tester) async {
      aturLayar(tester);
      addTearDown(() => tester.view.reset());

      await masukKuis(tester);
      final benar = jawabanBenar(0);
      expect(warnaKartu(tester, benar), PilihanJawaban.warnaIdle);

      await tester.tap(find.byKey(ValueKey('pilihan-$benar')));
      await tester.pump(); // frame pertama animasi dimulai

      // pump(Duration) di tengah durasi (175 dari 350 ms) → warna hasil
      // interpolasi: bukan lagi idle, belum sampai hijau final.
      await tester.pump(const Duration(milliseconds: 175));
      final tengah = warnaKartu(tester, benar);
      expect(tengah, isNot(PilihanJawaban.warnaIdle));
      expect(tengah, isNot(PilihanJawaban.warnaBenar));

      // Animasi selesai → hijau penuh, umpan balik muncul.
      await tester.pump(const Duration(milliseconds: 250));
      expect(warnaKartu(tester, benar), PilihanJawaban.warnaBenar);
      expect(find.text('Benar! +10 poin'), findsOneWidget);
    });

    testWidgets('jawab salah: kartu terpilih merah, jawaban benar tetap hijau',
        (tester) async {
      aturLayar(tester);
      addTearDown(() => tester.view.reset());

      await masukKuis(tester);
      final benar = jawabanBenar(0);
      final salah = (benar + 1) % 4;

      await tester.tap(find.byKey(ValueKey('pilihan-$salah')));
      await tester.pump();
      await tester.pump(Motion.pilihanJawaban);

      expect(warnaKartu(tester, salah), PilihanJawaban.warnaSalah);
      expect(warnaKartu(tester, benar), PilihanJawaban.warnaBenar);
      expect(find.textContaining('Salah. Jawaban benar:'), findsOneWidget);
    });

    testWidgets('skor berganti lewat AnimatedSwitcher: dua angka tampil di tengah transisi',
        (tester) async {
      aturLayar(tester);
      addTearDown(() => tester.view.reset());

      await masukKuis(tester);
      await tester.tap(find.byKey(ValueKey('pilihan-${jawabanBenar(0)}')));
      await tester.pump();

      // Separuh durasi gantiSkor (150 dari 300 ms): anak lama ('0')
      // sedang keluar sementara anak baru ('10') sedang masuk.
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('0'), findsOneWidget);
      expect(find.text('10'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('0'), findsNothing);
      expect(find.text('10'), findsOneWidget);
    });

    testWidgets('bar waktu 15 detik berjalan lalu berhenti saat menjawab',
        (tester) async {
      aturLayar(tester);
      addTearDown(() => tester.view.reset());

      await masukKuis(tester);
      // 0,5 dtk transisi sudah terpakai → sisa ±96,7%.
      expect(lebarBar(tester), closeTo(0.967, 0.03));

      // 3,5 detik sejak mulai → sisa ±77%.
      await tester.pump(const Duration(seconds: 3));
      expect(lebarBar(tester), closeTo(0.77, 0.05));
      expect(find.text('12 detik'), findsOneWidget);

      // Menjawab memanggil stop() → bar membeku.
      await tester.tap(find.byKey(ValueKey('pilihan-${jawabanBenar(0)}')));
      await tester.pump();
      final saatBerhenti = lebarBar(tester);

      await tester.pump(const Duration(seconds: 2));
      expect(lebarBar(tester), closeTo(saatBerhenti, 0.001));
      expect(find.text('12 detik'), findsOneWidget);
    });

    testWidgets('waktu 15 detik habis: soal dianggap gagal & jawaban benar ditandai',
        (tester) async {
      aturLayar(tester);
      addTearDown(() => tester.view.reset());

      await masukKuis(tester);
      await tester.pump(const Duration(seconds: 16));
      // Beri frame untuk membangun ulang + animasi warna 350 ms selesai.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.textContaining('Waktu habis!'), findsOneWidget);
      expect(
        warnaKartu(tester, jawabanBenar(0)),
        PilihanJawaban.warnaBenar,
        reason: 'jawaban benar tetap diberi tahu hijau',
      );
    });

    testWidgets('hasil: skor menghitung naik 0 → 50, dicek di tengah animasi',
        (tester) async {
      aturLayar(tester);
      addTearDown(() => tester.view.reset());

      await masukKuis(tester);
      // Jawab kelima soal dengan benar → skor 50.
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.byKey(ValueKey('pilihan-${jawabanBenar(i)}')));
        await tester.pump(); // proses onTap
        await tester.pump(const Duration(milliseconds: 400));
        await tester.tap(find.text(i < 4 ? 'Soal Berikutnya' : 'Lihat Hasil'));
        await tester.pump(); // proses onTap
        await tester.pump(const Duration(milliseconds: 500));
      }

      expect(find.byType(HasilScreen), findsOneWidget);

      // Tengah animasi hitungSkor (600 dari 1200 ms): nilai strictly
      // antara 0 dan 50.
      await tester.pump(const Duration(milliseconds: 100));
      final tengah = int.parse(
        tester.widget<Text>(find.byKey(const ValueKey('skor-akhir'))).data!,
      );
      expect(tengah, greaterThan(0));
      expect(tengah, lessThan(50));

      // Animasi selesai → tepat 50.
      await tester.pump(const Duration(milliseconds: 1100));
      final akhir = int.parse(
        tester.widget<Text>(find.byKey(const ValueKey('skor-akhir'))).data!,
      );
      expect(akhir, 50);

      // Tombol Ulangi Kuis membawa kembali ke KuisScreen.
      await tester.tap(find.text('Ulangi Kuis'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(KuisScreen), findsOneWidget);
      expect(find.text('Soal 1 dari 5'), findsOneWidget);
    });

    testWidgets('disableAnimations: durasi nol, warna berubah instan',
        (tester) async {
      aturLayar(tester);
      addTearDown(() => tester.view.reset());

      // Animasi sistem dimatikan → Motion.durasi harus mengembalikan
      // Duration.zero sehingga AnimatedContainer langsung menuju warna final.
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData.fromView(tester.view)
              .copyWith(disableAnimations: true),
          child: buatApp(),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Fakultas'));
      await tester.pump(); // proses onTap
      await tester.pump(const Duration(milliseconds: 500));

      final benar = jawabanBenar(0);
      await tester.tap(find.byKey(ValueKey('pilihan-$benar')));
      await tester.pump(); // satu frame saja — tanpa animasi harus selesai
      expect(warnaKartu(tester, benar), PilihanJawaban.warnaBenar);
    });
  });
}
