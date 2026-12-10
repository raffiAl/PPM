/// Widget test untuk [TambahTransaksiScreen].
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nusa_kas/domain/models/transaksi.dart';
import 'package:nusa_kas/ui/kas/kas_view_model.dart';
import 'package:nusa_kas/ui/kas/tambah_transaksi_screen.dart';

/// Membuka layar tambah transaksi lewat Navigator.push, karena layar ini
/// memanggil Navigator.pop saat penyimpanan berhasil.
Future<void> pumpForm(WidgetTester tester, KasViewModel viewModel) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            key: const Key('bukaForm'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TambahTransaksiScreen(viewModel: viewModel),
              ),
            ),
            child: const Text('Buka'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('bukaForm')));
  await tester.pumpAndSettle();
}

void main() {
  group('TambahTransaksiScreen', () {
    testWidgets('1. tap Simpan dengan form kosong menampilkan pesan error',
        (tester) async {
      final viewModel = KasViewModel();
      await pumpForm(tester, viewModel);

      await tester.tap(find.byKey(const Key('tombolSimpan')));
      await tester.pump();

      expect(find.text('Keterangan wajib diisi'), findsOneWidget);
      expect(find.text('Nominal wajib diisi'), findsOneWidget);
      expect(viewModel.transaksi, isEmpty);
    });

    testWidgets('2. mengisi form valid lalu Simpan menyimpan transaksi',
        (tester) async {
      final viewModel = KasViewModel();
      await pumpForm(tester, viewModel);

      await tester.enterText(
        find.byKey(const Key('fieldKeterangan')),
        'Iuran',
      );
      await tester.enterText(find.byKey(const Key('fieldNominal')), '50000');
      await tester.tap(find.byKey(const Key('tombolSimpan')));
      await tester.pump();

      expect(viewModel.transaksi.length, 1);
      final tersimpan = viewModel.transaksi.first;
      expect(tersimpan.keterangan, 'Iuran');
      expect(tersimpan.nominal, 50000);
      expect(tersimpan.jenis, JenisTransaksi.pemasukan);
    });

    testWidgets('3. nominal 0 ditolak dan transaksi tidak tersimpan',
        (tester) async {
      final viewModel = KasViewModel();
      await pumpForm(tester, viewModel);

      await tester.enterText(
        find.byKey(const Key('fieldKeterangan')),
        'Tes',
      );
      await tester.enterText(find.byKey(const Key('fieldNominal')), '0');
      await tester.tap(find.byKey(const Key('tombolSimpan')));
      await tester.pump();

      expect(find.text('Nominal harus lebih dari 0'), findsOneWidget);
      expect(viewModel.transaksi, isEmpty);
    });

    testWidgets(
        '4. pengeluaran melebihi saldo ditolak dengan SnackBar',
        (tester) async {
      final viewModel = KasViewModel();
      // Seed saldo 50000 lewat pemasukan.
      await viewModel.tambahTransaksi(
        keterangan: 'Modal awal',
        nominal: 50000,
        jenis: JenisTransaksi.pemasukan,
      );
      await pumpForm(tester, viewModel);

      await tester.enterText(
        find.byKey(const Key('fieldKeterangan')),
        'Belanja',
      );
      await tester.enterText(find.byKey(const Key('fieldNominal')), '60000');
      await tester.tap(find.byKey(const Key('dropdownJenis')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pengeluaran').last);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('tombolSimpan')));
      await tester.pump();

      expect(
        find.text('Pengeluaran melebihi saldo saat ini'),
        findsOneWidget,
      );
      expect(viewModel.transaksi.length, 1);
    });
  });
}
