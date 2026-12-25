import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_kantin/domain/models/menu_item.dart';
import 'package:nusa_kantin/main.dart' as app;
import 'package:nusa_kantin/ui/core/window_size.dart';
import 'package:nusa_kantin/ui/menu/menu_view_model.dart';
import 'package:nusa_kantin/ui/menu/widgets/menu_detail.dart';

/// Membangun aplikasi penuh (dengan seluruh provider-nya), sehingga
/// widget test menguji aplikasi persis seperti yang dijalankan pengguna.
Widget buatApp() => const app.NusaKantinApp();

/// Ukuran fisik perangkat contoh — diset lewat `tester.view.physicalSize`
/// sesuai instruksi tugas, lalu dikembalikan dengan `tester.view.reset()`.
const ukuranHP = Size(390, 844); // HP portrait
const ukuranHPLandscape = Size(844, 390); // HP landscape
const ukuranTablet = Size(1280, 800); // tablet landscape

void aturUkuran(WidgetTester tester, Size fisik, {double dpr = 1.0}) {
  tester.view.physicalSize = fisik;
  tester.view.devicePixelRatio = dpr;
}

void main() {
  group('unit: window_size', () {
    test('batas compact < 600, medium 600-839, expanded >= 840', () {
      expect(windowSizeFrom(const Size(599, 1000)), WindowSize.compact);
      expect(windowSizeFrom(const Size(360, 640)), WindowSize.compact);
      expect(windowSizeFrom(const Size(600, 1000)), WindowSize.medium);
      expect(windowSizeFrom(const Size(839, 1000)), WindowSize.medium);
      expect(windowSizeFrom(const Size(840, 1000)), WindowSize.expanded);
      expect(windowSizeFrom(const Size(1280, 800)), WindowSize.expanded);
    });
  });

  group('unit: MenuViewModel & model', () {
    test('harga terformat dengan pemisah ribuan', () {
      const item = MenuItem(
        id: 'x',
        nama: 'Nasi Goreng',
        kategori: 'Makanan',
        harga: 15000,
        deskripsi: 'tes',
      );
      expect(item.hargaFormat, 'Rp 15.000');
    });

    test('filter kategori bekerja', () {
      final vm = MenuViewModel();
      expect(vm.kategoriAktif, 'Semua');
      expect(vm.menuTerfilter.length, 10);
      vm.pilihKategori('Minuman');
      expect(vm.menuTerfilter, isNotEmpty);
      expect(
        vm.menuTerfilter.every((m) => m.kategori == 'Minuman'),
        isTrue,
      );
      vm.pilihKategori('Semua');
      expect(vm.menuTerfilter.length, 10);
    });
  });

  group('widget: layout responsif (tester.view.physicalSize)', () {
    testWidgets('ukuran HP -> NavigationBar + ListView menu', (tester) async {
      aturUkuran(tester, ukuranHP);
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(buatApp());
      await tester.pumpAndSettle();

      // Navigasi HP memakai NavigationBar, bukan NavigationRail.
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      // Daftar menu di HP adalah ListView (bukan GridView).
      expect(find.byType(ListView), findsWidgets);
      expect(find.byType(GridView), findsNothing);

      // Item menu pertama tampil.
      expect(find.text('Nasi Goreng Kampus'), findsOneWidget);
    });

    testWidgets('ukuran tablet -> NavigationRail + grid + panel detail',
        (tester) async {
      aturUkuran(tester, ukuranTablet);
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(buatApp());
      await tester.pumpAndSettle();

      // Navigasi tablet memakai NavigationRail.
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      // Grid menu memakai SliverGridDelegateWithMaxCrossAxisExtent.
      final grid = tester.widget<GridView>(find.byType(GridView));
      expect(grid.gridDelegate,
          isA<SliverGridDelegateWithMaxCrossAxisExtent>());

      // Panel detail menu tampil di samping (master-detail).
      expect(find.byType(MenuDetail), findsOneWidget);
      expect(find.text('Tambah ke Pesanan'), findsOneWidget);
    });

    testWidgets('menambah item lalu cek pesanan & total', (tester) async {
      aturUkuran(tester, ukuranHP);
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(buatApp());
      await tester.pumpAndSettle();

      // Buka detail item pertama (bottom sheet di HP).
      await tester.tap(find.text('Nasi Goreng Kampus'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tambah ke Pesanan'));
      await tester.pumpAndSettle();

      // Pindah ke tab Pesanan.
      await tester.tap(find.text('Pesanan'));
      await tester.pumpAndSettle();

      // Item + total (15.000) muncul di halaman pesanan.
      expect(find.text('Nasi Goreng Kampus'), findsOneWidget);
      expect(find.text('Rp 15.000'), findsWidgets);
    });

    testWidgets('HP landscape + teks 200% -> tidak ada overflow', (tester) async {
      aturUkuran(tester, ukuranHPLandscape);
      addTearDown(() => tester.view.reset());

      // Perbesar teks sistem ke 200% lewat platformDispatcher,
      // bukan membungkus MediaQuery (yang justru menimpa size layar).
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(buatApp());
      await tester.pumpAndSettle();

      // Exception RenderFlex overflow otomatis menggagalkan test;
      // assert tambahan ini membuatnya eksplisit.
      expect(tester.takeException(), isNull);

      // Navigasi landscape memakai NavigationRail (medium).
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });
  });
}
