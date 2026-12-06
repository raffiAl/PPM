import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/jadwal_perawatan_repository.dart';
import '../../domain/models/jadwal_perawatan.dart';
import '../core/empty_view.dart';
import '../core/error_view.dart';
import '../core/loading_view.dart';
import 'jadwal_view_model.dart';

/// Halaman Jadwal: data utama per kategori lewat SegmentedButton.
class JadwalScreen extends StatefulWidget {
  const JadwalScreen({super.key});

  @override
  State<JadwalScreen> createState() => _JadwalScreenState();
}

class _JadwalScreenState extends State<JadwalScreen> {
  JadwalViewModel? _viewModel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _viewModel ??= JadwalViewModel(
        repository: context.read<JadwalPerawatanRepository>(),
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
          return const LoadingView(pesan: 'Memuat jadwal perawatan...');
        }
        if (viewModel.error.isNotEmpty) {
          return ErrorView(
            pesan: viewModel.error,
            onCobaLagi: viewModel.load,
          );
        }
        return _IsiJadwal(viewModel: viewModel);
      },
    );
  }
}

/// Isi halaman Jadwal ketika data sudah siap.
class _IsiJadwal extends StatelessWidget {
  final JadwalViewModel viewModel;

  const _IsiJadwal({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final jadwal = viewModel.jadwalTersaring;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Perawatan'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SegmentedButton<String>(
              segments: JadwalViewModel.kategori
                  .map(
                    (kategori) => ButtonSegment<String>(
                      value: kategori,
                      label: Text(kategori),
                    ),
                  )
                  .toList(),
              selected: {viewModel.kategoriTerpilih},
              onSelectionChanged: (pilihan) {
                viewModel.pilihKategori(pilihan.first);
              },
            ),
          ),
          Expanded(
            child: jadwal.isEmpty
                ? EmptyView(
                    pesan:
                        'Belum ada jadwal untuk kategori ${viewModel.kategoriTerpilih}.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: jadwal.length,
                    itemBuilder: (context, indeks) {
                      return _KartuJadwal(jadwal: jadwal[indeks]);
                    },
                  ),
          ),
        ],
      ),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    jadwal.namaTanaman,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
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
                    jadwal.kategori,
                    style: TextStyle(
                      color: skema.onSecondaryContainer,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.event, size: 18),
                const SizedBox(width: 4),
                Text('${jadwal.hari} - ${jadwal.jam} WIB'),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.wb_sunny_outlined, size: 18),
                const SizedBox(width: 4),
                Expanded(child: Text(jadwal.kegiatan)),
              ],
            ),
            if (jadwal.catatan.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.notes, size: 18),
                  const SizedBox(width: 4),
                  Expanded(child: Text(jadwal.catatan)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
