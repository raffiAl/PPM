import 'package:flutter/material.dart';

import '../../../domain/models/menu_item.dart';

/// Grid menu untuk tablet, memakai `SliverGridDelegateWithMaxCrossAxisExtent`
/// sesuai instruksi tugas: lebar tiap tile dibatasi maksimum [maxTileWidth],
/// jumlah kolom menyesuaikan diri secara otomatis.
class MenuGrid extends StatelessWidget {
  const MenuGrid({
    super.key,
    required this.menu,
    required this.menuTerpilih,
    required this.onTap,
    this.maxTileWidth = 260,
  });

  final List<MenuItem> menu;
  final MenuItem? menuTerpilih;
  final ValueChanged<MenuItem> onTap;

  /// Lebar maksimum satu tile grid (logis, dalam pixel logis).
  final double maxTileWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (menu.isEmpty) {
      return Center(
        child: Text(
          'Tidak ada menu pada kategori ini.',
          style: theme.textTheme.bodyLarge,
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: maxTileWidth,
        mainAxisExtent: 148, // tinggi tile tetap agar konten tidak terpotong
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: menu.length,
      itemBuilder: (context, index) {
        final item = menu[index];
        final terpilih = item.id == menuTerpilih?.id;
        return Card(
          elevation: terpilih ? 3 : 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: terpilih
                ? BorderSide(color: theme.colorScheme.primary, width: 2)
                : BorderSide(color: theme.colorScheme.outlineVariant),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => onTap(item),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Text(
                        item.deskripsi,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.colorScheme.outline),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Harga + kategori disusun menyesuaikan ruang tile:
                    // sejajar saat lebar cukup, menumpuk saat teks besar.
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final sempit = constraints.maxWidth < 150;
                        if (sempit) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _Harga(item: item),
                              const SizedBox(height: 2),
                              _Kategori(item: item),
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: _Harga(item: item)),
                            const SizedBox(width: 8),
                            _Kategori(item: item),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
          ),
        );
      },
    );
  }
}

/// Harga menu — dibungkus FittedBox agar menyusut saat teks diperbesar.
class _Harga extends StatelessWidget {
  const _Harga({required this.item});

  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FittedBox(
      alignment: Alignment.centerLeft,
      fit: BoxFit.scaleDown,
      child: Text(
        item.hargaFormat,
        style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// Label kategori item.
class _Kategori extends StatelessWidget {
  const _Kategori({required this.item});

  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      item.kategori,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style:
          theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.outline),
    );
  }
}
