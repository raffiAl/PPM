import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/jadwal_perawatan_repository.dart';
import '../../data/repositories/tugas_kebun_repository.dart';
import '../../domain/models/jadwal_perawatan.dart';
import '../core/empty_view.dart';
import '../core/error_view.dart';
import '../core/loading_view.dart';
import 'home_view_model.dart';

/// Halaman Beranda: jadwal perawatan hari ini dan tugas yang belum selesai.
class HomeScreen extends StatefulWidget {
  /// Dipanggil ketika pengguna menekan tombol untuk membuka tab Checklist.
  final VoidCallback? onBukaChecklist;

  const HomeScreen({super.key, this.onBukaChecklist});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  HomeViewModel? _viewModel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _viewModel ??= HomeViewModel(
        jadwalRepository: context.read<JadwalPerawatanRepository>(),
        tugasRepository: context.read<TugasKebunRepository>(),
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
          return const LoadingView(pesan: 'Memuat kebun Anda...');
        }
        if (viewModel.error.isNotEmpty) {
          return ErrorView(
            pesan: viewModel.error,
            onCobaLagi: viewModel.load,
          );
        }
        return _IsiBeranda(
          viewModel: viewModel,
          onBukaChecklist: widget.onBukaChecklist,
        );
      },
    );
  }
}

/// Isi Beranda ketika data sudah siap.
class _IsiBeranda extends StatelessWidget {
  final HomeViewModel viewModel;
  final VoidCallback? onBukaChecklist;

  const _IsiBeranda({
    required this.viewModel,
    required this.onBukaChecklist,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kebun Rumah'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Selamat berkebun! Hari ini hari ${viewModel.hariIni}.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          _BagianJadwalHariIni(viewModel: viewModel),
          const SizedBox(height: 16),
          _BagianTugas(
            viewModel: viewModel,
            onBukaChecklist: onBukaChecklist,
          ),
        ],
      ),
    );
  }
}

/// Bagian pertama: jadwal perawatan untuk hari ini.
class _BagianJadwalHariIni extends StatelessWidget {
  final HomeViewModel viewModel;

  const _BagianJadwalHariIni({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final jadwal = viewModel.jadwalHariIni;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Perawatan hari ini',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        if (jadwal.isEmpty)
          const EmptyView(
            pesan: 'Tidak ada perawatan terjadwal untuk hari ini.',
          )
        else
          ...jadwal.map((satu) => _KartuJadwal(jadwal: satu)),
      ],
    );
  }
}

/// Kartu satu jadwal perawatan.
class _KartuJadwal extends StatelessWidget {
  final JadwalPerawatan jadwal;

  const _KartuJadwal({required this.jadwal});

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: skema.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.grass,
                color: skema.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${jadwal.namaTanaman} - ${jadwal.kegiatan}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text('${jadwal.kategori} - ${jadwal.jam} WIB'),
                  if (jadwal.catatan.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      jadwal.catatan,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bagian kedua: tugas kebun yang belum selesai.
class _BagianTugas extends StatelessWidget {
  final HomeViewModel viewModel;
  final VoidCallback? onBukaChecklist;

  const _BagianTugas({
    required this.viewModel,
    required this.onBukaChecklist,
  });

  @override
  Widget build(BuildContext context) {
    final tugas = viewModel.tugasBelumSelesai;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Tugas belum selesai (${viewModel.jumlahTugasBelumSelesai})',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: onBukaChecklist,
              icon: const Icon(Icons.checklist),
              label: const Text('Lihat Checklist'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (tugas.isEmpty)
          const EmptyView(
            pesan: 'Semua tugas kebun sudah selesai. Kerja bagus!',
          )
        else
          ...tugas.map(
            (satu) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.task_alt_outlined),
                title: Text(satu.judul),
                subtitle: Text('${satu.hari} - prioritas ${satu.prioritas}'),
                dense: true,
              ),
            ),
          ),
      ],
    );
  }
}
