/// Form tambah transaksi (pemasukan / pengeluaran).
library;

import 'package:flutter/material.dart';

import 'package:nusa_kas/domain/kas_calculator.dart';
import 'package:nusa_kas/domain/models/transaksi.dart';
import 'package:nusa_kas/ui/kas/kas_view_model.dart';

/// Halaman form untuk menambah transaksi baru.
class TambahTransaksiScreen extends StatefulWidget {
  const TambahTransaksiScreen({super.key, required this.viewModel});

  final KasViewModel viewModel;

  @override
  State<TambahTransaksiScreen> createState() => _TambahTransaksiScreenState();
}

class _TambahTransaksiScreenState extends State<TambahTransaksiScreen> {
  final formKey = GlobalKey<FormState>();
  final _keteranganController = TextEditingController();
  final _nominalController = TextEditingController();
  JenisTransaksi _jenisTerpilih = JenisTransaksi.pemasukan;

  @override
  void dispose() {
    _keteranganController.dispose();
    _nominalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Transaksi')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('fieldKeterangan'),
              controller: _keteranganController,
              decoration: const InputDecoration(
                labelText: 'Keterangan',
                border: OutlineInputBorder(),
              ),
              validator: (nilai) =>
                  (nilai == null || nilai.trim().isEmpty)
                      ? 'Keterangan wajib diisi'
                      : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('fieldNominal'),
              controller: _nominalController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Nominal',
                border: OutlineInputBorder(),
              ),
              validator: KasCalculator.validasiNominal,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<JenisTransaksi>(
              key: const Key('dropdownJenis'),
              initialValue: _jenisTerpilih,
              decoration: const InputDecoration(
                labelText: 'Jenis',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: JenisTransaksi.pemasukan,
                  child: Text('Pemasukan'),
                ),
                DropdownMenuItem(
                  value: JenisTransaksi.pengeluaran,
                  child: Text('Pengeluaran'),
                ),
              ],
              onChanged: (nilai) {
                if (nilai != null) {
                  setState(() => _jenisTerpilih = nilai);
                }
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              key: const Key('tombolSimpan'),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final error = await widget.viewModel.tambahTransaksi(
                  keterangan: _keteranganController.text,
                  nominal: int.parse(_nominalController.text),
                  jenis: _jenisTerpilih,
                );
                if (!context.mounted) return;
                if (error == null) {
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(error),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
