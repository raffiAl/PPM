/// Integration test NusaKas: alur lengkap tambah dua transaksi lalu cek saldo.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:nusa_kas/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('menambah dua transaksi lalu memeriksa saldo', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    // Awal: kosong
    expect(find.text('Belum ada transaksi'), findsOneWidget);

    // Transaksi 1: pemasukan 100000
    await tester.tap(find.byKey(const Key('fabTambah')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('fieldKeterangan')),
      'Iuran anggota',
    );
    await tester.enterText(find.byKey(const Key('fieldNominal')), '100000');
    await tester.tap(find.byKey(const Key('tombolSimpan')));
    await tester.pumpAndSettle();

    // Transaksi 2: pengeluaran 30000
    await tester.tap(find.byKey(const Key('fabTambah')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('fieldKeterangan')),
      'Beli kertas',
    );
    await tester.enterText(find.byKey(const Key('fieldNominal')), '30000');
    await tester.tap(find.byKey(const Key('dropdownJenis')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Pengeluaran').last);
    await tester.tap(find.text('Pengeluaran').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tombolSimpan')));
    await tester.pumpAndSettle();

    // Verifikasi
    expect(find.text('Rp 70.000'), findsOneWidget); // saldo
    expect(find.text('Rp 100.000'), findsOneWidget); // total pemasukan
    expect(find.text('Rp 30.000'), findsOneWidget); // total pengeluaran
    expect(find.byType(ListTile), findsNWidgets(2));
    expect(find.text('Iuran anggota'), findsOneWidget);
    expect(find.text('Beli kertas'), findsOneWidget);
  });
}
