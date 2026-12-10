/// Halaman utama aplikasi: saldo, statistik, dan daftar transaksi.
library;

import 'package:flutter/material.dart';

import 'package:nusa_kas/domain/models/transaksi.dart';
import 'package:nusa_kas/ui/kas/kas_view_model.dart';
import 'package:nusa_kas/ui/kas/tambah_transaksi_screen.dart';

/// Memformat angka menjadi format rupiah, contoh: 70000 -> 'Rp 70.000'.
String formatRupiah(int nilai) => 'Rp ${nilai.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (m) => '.',
    )}';

/// Memformat tanggal menjadi 'dd/MM/yyyy'.
String formatTanggal(DateTime t) =>
    '${t.day.toString().padLeft(2, '0')}/${t.month.toString().padLeft(2, '0')}/${t.year}';

/// Halaman utama NusaKas.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.viewModel});

  final KasViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NusaKas')),
      floatingActionButton: FloatingActionButton(
        key: const Key('fabTambah'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TambahTransaksiScreen(viewModel: viewModel),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          'Saldo',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatRupiah(viewModel.saldo),
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: _KartuStatistik(
                        label: 'Total Pemasukan',
                        nilai: formatRupiah(viewModel.totalPemasukan),
                        warna: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _KartuStatistik(
                        label: 'Total Pengeluaran',
                        nilai: formatRupiah(viewModel.totalPengeluaran),
                        warna: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: viewModel.transaksi.isEmpty
                    ? const Center(child: Text('Belum ada transaksi'))
                    : ListView.builder(
                        itemCount: viewModel.transaksi.length,
                        itemBuilder: (context, indeks) => _buatItemTransaksi(
                          context,
                          viewModel.transaksi[indeks],
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Menyusun satu item daftar transaksi yang bisa di-swipe untuk hapus.
  Widget _buatItemTransaksi(BuildContext context, Transaksi transaksi) {
    final pemasukan = transaksi.jenis == JenisTransaksi.pemasukan;
    return Dismissible(
      key: ValueKey(transaksi.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) {
        viewModel.hapusTransaksi(transaksi.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaksi dihapus')),
        );
      },
      child: ListTile(
        leading: Icon(
          pemasukan ? Icons.arrow_downward : Icons.arrow_upward,
          color: pemasukan ? Colors.green : Colors.red,
        ),
        title: Text(transaksi.keterangan),
        subtitle: Text(
          '${pemasukan ? 'Pemasukan' : 'Pengeluaran'} '
          '${formatTanggal(transaksi.tanggal)}',
        ),
        trailing: Text(
          '${pemasukan ? '+' : '-'}${formatRupiah(transaksi.nominal)}',
          style: TextStyle(
            color: pemasukan ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

/// Kartu kecil untuk statistik pemasukan / pengeluaran.
class _KartuStatistik extends StatelessWidget {
  const _KartuStatistik({
    required this.label,
    required this.nilai,
    required this.warna,
  });

  final String label;
  final String nilai;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(
              nilai,
              style: TextStyle(
                color: warna,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
