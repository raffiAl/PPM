import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/tips_kebun_repository.dart';
import '../../domain/models/tips_kebun.dart';
import '../core/empty_view.dart';
import '../core/error_view.dart';
import '../core/loading_view.dart';
import 'panduan_view_model.dart';

/// Halaman Panduan Kebun (fitur buatan sendiri).
///
/// Fitur: (a) kotak pencarian judul, (b) filter kategori FilterChip untuk
/// Semua, Penanaman, Perawatan, Hama, Panen, dan Tersimpan, (c) tombol
/// simpan pada setiap tips, dan (d) rincian tips yang terbuka saat kartu
/// disentuh. Logika pencarian dan filter ada di PanduanViewModel.
class PanduanScreen extends StatefulWidget {
  const PanduanScreen({super.key});

  @override
  State<PanduanScreen> createState() => _PanduanScreenState();
}

class _PanduanScreenState extends State<PanduanScreen> {
  PanduanViewModel? _viewModel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _viewModel ??= PanduanViewModel(
        repository: context.read<TipsKebunRepository>(),
      )..load();
  }

  @override
  void dispose() {
    _viewModel?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = _viewModel;
    if (viewModel == null) {
      return const SizedBox.shrink();
    }
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        if (viewModel.isLoading) {
          return const LoadingView(pesan: 'Memuat panduan kebun...');
        }
        if (viewModel.error.isNotEmpty) {
          return ErrorView(
            pesan: viewModel.error,
            onCobaLagi: viewModel.load,
          );
        }
        return _IsiPanduan(viewModel: viewModel);
      },
    );
  }
}

/// Isi halaman Panduan ketika data sudah siap.
class _IsiPanduan extends StatelessWidget {
  final PanduanViewModel viewModel;

  const _IsiPanduan({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final tips = viewModel.tipsTersaring;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panduan Kebun'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Cari judul atau ringkasan tips...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
              textInputAction: TextInputAction.search,
              onChanged: (nilai) {
                viewModel.setKataKunci(nilai);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              key: const Key('daftar-chip-kategori'),
              spacing: 8,
              runSpacing: 4,
              children: PanduanViewModel.daftarKategori
                  .map(
                    (kategori) => FilterChip(
                        label: kategori == 'Tersimpan'
                            ? Text(
                                'Tersimpan (${viewModel.jumlahTersimpan})',
                              )
                            : Text(kategori),
                        selected:
                            viewModel.kategoriTerpilih == kategori,
                        onSelected: (dipilih) {
                          if (dipilih) {
                            viewModel.pilihKategori(kategori);
                          }
                        },
                      ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: tips.isEmpty
                ? const EmptyView(
                    pesan:
                        'Tidak ada tips yang cocok dengan pencarian atau filter.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: tips.length,
                    itemBuilder: (context, indeks) {
                      return _KartuTips(
                        tips: tips[indeks],
                        viewModel: viewModel,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Kartu satu tips; rincian terbuka saat kartu disentuh.
class _KartuTips extends StatelessWidget {
  final TipsKebun tips;
  final PanduanViewModel viewModel;

  const _KartuTips({required this.tips, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          // Buka rincian lewat dialog agar isi lengkap terbaca.
          showModalBottomSheet<void>(
            context: context,
            builder: (context) => _RincianTips(tips: tips),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tips.judul,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: viewModel.apakahTersimpan(tips.id)
                        ? 'Batalkan simpan'
                        : 'Simpan tips',
                    onPressed: () {
                      viewModel.toggleSimpan(tips.id);
                    },
                    icon: Icon(
                      viewModel.apakahTersimpan(tips.id)
                          ? Icons.bookmark
                          : Icons.bookmark_border,
                      color: viewModel.apakahTersimpan(tips.id)
                          ? skema.primary
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(tips.ringkasan),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: skema.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      tips.kategori,
                      style: TextStyle(
                        color: skema.onSecondaryContainer,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${tips.tanggal} - ${tips.estimasiMenit} menit baca',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rincian tips berisi isi lengkap.
class _RincianTips extends StatelessWidget {
  final TipsKebun tips;

  const _RincianTips({required this.tips});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            tips.judul,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            '${tips.kategori} - ${tips.tanggal} - ${tips.estimasiMenit} menit baca',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const Divider(height: 24),
          Text(tips.ringkasan),
          const SizedBox(height: 12),
          Text(tips.isi),
        ],
      ),
    );
  }
}
