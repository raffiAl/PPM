import 'package:flutter/material.dart';

import '../kategori/kategori_screen.dart' show KategoriVisual;
import '../kuis/kuis_screen.dart';
import '../core/motion.dart';

/// Halaman hasil: skor akhir menghitung naik dari 0 memakai
/// [TweenAnimationBuilder], dilengkapi bar progres dan tombol
/// mengulang kuis / memilih kategori lain.
class HasilScreen extends StatelessWidget {
  const HasilScreen({
    super.key,
    required this.kategori,
    required this.skor,
    required this.jumlahBenar,
    required this.totalSoal,
  });

  final String kategori;
  final int skor;
  final int jumlahBenar;
  final int totalSoal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final skorMaks = totalSoal * 10;
    final persenBenar = jumlahBenar / totalSoal;
    final pesan = persenBenar == 1
        ? 'Sempurna! Kamu menguasai kampus ini'
        : persenBenar >= 0.6
            ? 'Bagus! Sedikit lagi sempurna'
            : 'Terus berlatih, kamu pasti bisa';

    return Scaffold(
      appBar: AppBar(title: Text('Hasil Kuis $kategori')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Ikon kategori melanjutkan rantai Hero dari KuisScreen.
                Hero(
                  tag: KategoriVisual.tagHero(kategori),
                  child: CircleAvatar(
                    radius: 32,
                    backgroundColor: KategoriVisual.warna(kategori),
                    child: Icon(
                      KategoriVisual.ikon(kategori),
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Skor Kamu', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),

                // Angka skor menghitung naik dari 0 → skor akhir.
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: skor.toDouble()),
                  duration: Motion.durasi(context, Motion.hitungSkor),
                  curve: Motion.kurvaHitung,
                  builder: (context, nilai, _) {
                    return Column(
                      children: [
                        Text(
                          '${nilai.round()}',
                          key: const ValueKey('skor-akhir'),
                          style: theme.textTheme.displayMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            height: 12,
                            child: Stack(
                              children: [
                                Container(
                                  color: theme
                                      .colorScheme.surfaceContainerHighest,
                                ),
                                FractionallySizedBox(
                                  key: const ValueKey('bar-hasil'),
                                  alignment: Alignment.centerLeft,
                                  widthFactor: nilai / skorMaks,
                                  child: Container(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  'dari $skorMaks poin',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.outline),
                ),
                const SizedBox(height: 20),
                Text(
                  'Kamu menjawab $jumlahBenar dari $totalSoal soal dengan benar',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  pesan,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.outline),
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          // Ulangi kuis kategori yang sama dari soal pertama.
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute<void>(
                              builder: (_) => KuisScreen(kategori: kategori),
                            ),
                          );
                        },
                        icon: const Icon(Icons.replay),
                        label: const Text('Ulangi Kuis'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context)
                            .popUntil((rute) => rute.isFirst),
                        icon: const Icon(Icons.category_outlined),
                        label: const Text('Kategori Lain'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
