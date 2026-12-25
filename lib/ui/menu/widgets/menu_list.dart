import 'package:flutter/material.dart';

import '../../../domain/models/menu_item.dart';

/// Daftar menu vertikal untuk HP (compact).
///
/// Menggunakan `ListView.builder` agar item dibuat secara lazy —
/// hanya widget yang terlihat yang dibangun, hemat memori.
class MenuList extends StatelessWidget {
  const MenuList({
    super.key,
    required this.menu,
    required this.menuTerpilih,
    required this.onTap,
  });

  final List<MenuItem> menu;
  final MenuItem? menuTerpilih;
  final ValueChanged<MenuItem> onTap;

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
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      itemCount: menu.length,
      itemBuilder: (context, index) {
        final item = menu[index];
        final terpilih = item.id == menuTerpilih?.id;
        return Padding(
          padding: EdgeInsets.only(bottom: index == menu.length - 1 ? 0 : 8),
          child: Card(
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
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Avatar(item: item),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.nama,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            item.deskripsi,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: theme.colorScheme.outline),
                          ),
                          const SizedBox(height: 6),
                          FittedBox(
                            alignment: Alignment.centerLeft,
                            fit: BoxFit.scaleDown,
                            child: Text(
                              item.hargaFormat,
                              style: theme.textTheme.titleSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Kotak berisi inisial nama menu sebagai "ikon" menu (tanpa gambar,
/// sehingga project tetap ringan dan fokus pada layout responsif).
class _Avatar extends StatelessWidget {
  const _Avatar({required this.item});

  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final warna = switch (item.kategori) {
      'Makanan' => theme.colorScheme.primaryContainer,
      'Minuman' => theme.colorScheme.secondaryContainer,
      _ => theme.colorScheme.tertiaryContainer,
    };
    return CircleAvatar(
      radius: 24,
      backgroundColor: warna,
      child: Text(
        item.nama.substring(0, 1),
        style: theme.textTheme.titleMedium
            ?.copyWith(color: theme.colorScheme.onSurface),
      ),
    );
  }
}
