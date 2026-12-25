import 'package:flutter/material.dart';

import '../../../domain/models/menu_item.dart';

/// Panel detail menu yang ditampilkan di samping daftar/grid pada layout
/// tablet (expanded), atau sebagai panel bawah pada layout compact.
///
/// Widget ini sengaja memakai [LayoutBuilder] karena ukurannya bergantung
/// pada ruang yang diberikan induknya (bukan ukuran layar): panel bisa
/// dapat lebar 360 px di split dua kolom, atau lebar penuh di HP.
class MenuDetail extends StatelessWidget {
  const MenuDetail({
    super.key,
    required this.item,
    required this.jumlahDiPesanan,
    required this.onTambah,
  });

  final MenuItem item;

  /// Jumlah item ini yang sudah masuk keranjang pesanan.
  final int jumlahDiPesanan;

  final VoidCallback onTambah;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Ruang sempit (mis. panel samping sempit / layar portrait kecil):
          // susunan vertikal penuh tanpa header horizontal.
          final sempit = constraints.maxWidth < 260;
          return CustomScrollView(
            // Seluruh panel bisa discroll. Saat ruang cukup, tombol
            // "tambah" tetap menempel di bawah karena sliver konten
            // memakai SliverFillRemaining (fill + scroll saat sempit).
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: sempit
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _judul(context),
                            const SizedBox(height: 8),
                            _chipKategori(theme),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _judul(context)),
                            const SizedBox(width: 8),
                            _chipKategori(theme),
                          ],
                        ),
                ),
              ),
              const SliverToBoxAdapter(
                child: Divider(height: 20, indent: 16, endIndent: 16),
              ),
              SliverFillRemaining(
                hasScrollBody: false, // konten mengecil/menjulur aman
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Deskripsi',
                              style: theme.textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.primary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.deskripsi,
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 12),
                            FittedBox(
                              alignment: Alignment.centerLeft,
                              fit: BoxFit.scaleDown,
                              child: Text(
                                item.hargaFormat,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: onTambah,
                              icon: const Icon(Icons.add_shopping_cart),
                              // maxLines + ellipsis wajib agar tidak overflow
                              // saat teks sistem diperbesar ke 200%.
                              label: Text(
                                jumlahDiPesanan > 0
                                    ? 'Tambah (${jumlahDiPesanan}x)'
                                    : 'Tambah ke Pesanan',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _judul(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      item.nama,
      style: theme.textTheme.titleLarge,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _chipKategori(ThemeData theme) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Chip(
          label: Text(item.kategori),
          labelStyle: theme.textTheme.labelMedium,
          visualDensity: VisualDensity.compact,
        ),
        if (jumlahDiPesanan > 0)
          Chip(
            label: Text('$jumlahDiPesanan di pesanan'),
            labelStyle: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
            ),
            backgroundColor: theme.colorScheme.primaryContainer,
            visualDensity: VisualDensity.compact,
          ),
      ],
    );
  }
}
