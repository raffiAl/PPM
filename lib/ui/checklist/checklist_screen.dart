import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/tugas_kebun_repository.dart';
import '../../domain/models/tugas_kebun.dart';
import '../core/empty_view.dart';
import '../core/error_view.dart';
import '../core/loading_view.dart';
import 'checklist_view_model.dart';

/// Halaman Checklist: daftar tugas kebun dengan CheckboxListTile.
///
/// Item yang belum selesai berada di bagian "Belum selesai". Item yang
/// dicentang berpindah ke bagian "Selesai" di bawahnya, dan kembali ke atas
/// jika centangnya dihapus.
class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  ChecklistViewModel? _viewModel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _viewModel ??= ChecklistViewModel(
        repository: context.read<TugasKebunRepository>(),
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
          return const LoadingView(pesan: 'Memuat tugas kebun...');
        }
        if (viewModel.error.isNotEmpty) {
          return ErrorView(
            pesan: viewModel.error,
            onCobaLagi: viewModel.load,
          );
        }
        return _IsiChecklist(viewModel: viewModel);
      },
    );
  }
}

/// Isi halaman Checklist ketika data sudah siap.
class _IsiChecklist extends StatelessWidget {
  final ChecklistViewModel viewModel;

  const _IsiChecklist({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final belumSelesai = viewModel.belumSelesai;
    final selesai = viewModel.selesai;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checklist Tugas Kebun'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Belum selesai (${belumSelesai.length})',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          if (belumSelesai.isEmpty)
            const EmptyView(
              pesan: 'Tidak ada tugas yang belum selesai. Kerja bagus!',
            )
          else
            ...belumSelesai.map(
              (tugas) => _ItemTugas(
                tugas: tugas,
                viewModel: viewModel,
              ),
            ),
          const SizedBox(height: 16),
          Text(
            'Selesai (${selesai.length})',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          if (selesai.isEmpty)
            const EmptyView(
              pesan: 'Belum ada tugas yang selesai.',
            )
          else
            ...selesai.map(
              (tugas) => _ItemTugas(
                tugas: tugas,
                viewModel: viewModel,
              ),
            ),
        ],
      ),
    );
  }
}

/// Satu baris tugas dengan CheckboxListTile.
class _ItemTugas extends StatelessWidget {
  final TugasKebun tugas;
  final ChecklistViewModel viewModel;

  const _ItemTugas({required this.tugas, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: CheckboxListTile(
        value: tugas.selesai,
        onChanged: (nilai) {
          viewModel.toggle(tugas);
        },
        title: Text(
          tugas.judul,
          style: tugas.selesai
              ? TextStyle(color: skema.outline)
              : null,
        ),
        subtitle: Text('${tugas.hari} - prioritas ${tugas.prioritas}'),
        secondary: tugas.prioritas == 'Tinggi'
            ? Icon(Icons.priority_high, color: skema.error)
            : tugas.prioritas == 'Sedang'
                ? Icon(Icons.arrow_upward, color: skema.tertiary)
                : Icon(Icons.remove, color: skema.outline),
      ),
    );
  }
}
