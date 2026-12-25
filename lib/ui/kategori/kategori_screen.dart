import 'package:flutter/material.dart';

import '../../data/repositories/soal_repository.dart';
import '../kuis/kuis_screen.dart';

/// Ikon, warna, dan tag Hero tiap kategori — dipakai bersama oleh
/// KategoriScreen (Hero sumber) dan KuisScreen (Hero tujuan).
class KategoriVisual {
  KategoriVisual._();

  static IconData ikon(String kategori) => switch (kategori) {
        'Fakultas' => Icons.school,
        'Fasilitas' => Icons.local_library,
        'Sejarah' => Icons.history_edu,
        _ => Icons.quiz,
      };

  static Color warna(String kategori) => switch (kategori) {
        'Fakultas' => const Color(0xFF3949AB),
        'Fasilitas' => const Color(0xFF00897B),
        'Sejarah' => const Color(0xFF8E24AA),
        _ => const Color(0xFF546E7A),
      };

  /// Tag Hero harus identik di kedua ujung animasi.
  static String tagHero(String kategori) => 'hero-kategori-$kategori';

  static String deskripsi(String kategori) => switch (kategori) {
        'Fakultas' => 'Struktur fakultas & program studi UNP',
        'Fasilitas' => 'Perpustakaan, akreditasi & layanan kampus',
        'Sejarah' => 'Perjalanan Nusa Putra sejak 2002',
        _ => 'Kuis pengetahuan kampus',
      };
}

/// Halaman pertama: daftar kategori kuis. Ikon tiap kategori dibungkus
/// [Hero] agar "terbang" ke halaman kuis saat kategori dipilih.
class KategoriScreen extends StatelessWidget {
  const KategoriScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final kategori = const SoalRepository().ambilKategori();

    return Scaffold(
      appBar: AppBar(
        title: const Text('NusaKuis'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Pilih Kategori',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '5 soal per kategori · 15 detik per soal · +10 poin per jawaban benar',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.outline),
            ),
            const SizedBox(height: 16),
            for (final k in kategori)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _KartuKategori(kategori: k),
              ),
          ],
        ),
      ),
    );
  }
}

class _KartuKategori extends StatelessWidget {
  const _KartuKategori({required this.kategori});

  final String kategori;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => KuisScreen(kategori: kategori),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Ikon kategori dibungkus Hero — inilah sumber animasi
              // hero menuju KuisScreen.
              Hero(
                tag: KategoriVisual.tagHero(kategori),
                child: CircleAvatar(
                  radius: 28,
                  backgroundColor: KategoriVisual.warna(kategori),
                  child: Icon(
                    KategoriVisual.ikon(kategori),
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(kategori,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      KategoriVisual.deskripsi(kategori),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.outline),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
