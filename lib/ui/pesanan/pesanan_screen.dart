import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/menu_item.dart';

/// Satu baris pesanan: item menu + jumlah porsi yang dipesan.
/// Immutable: perubahan jumlah menghasilkan salinan baru lewat [copyWith].
class PesananItem {
  const PesananItem({required this.menu, required this.jumlah});

  final MenuItem menu;
  final int jumlah;

  int get subtotal => menu.harga * jumlah;

  PesananItem copyWith({MenuItem? menu, int? jumlah}) => PesananItem(
        menu: menu ?? this.menu,
        jumlah: jumlah ?? this.jumlah,
      );
}

/// Controller keranjang pesanan (dibagikan ke seluruh UI lewat provider).
class PesananController extends ChangeNotifier {
  final List<PesananItem> _items = [];

  /// Daftar pesanan (read-only dari luar).
  List<PesananItem> get items => List.unmodifiable(_items);

  /// Total harga seluruh pesanan.
  int get total => _items.fold(0, (total, item) => total + item.subtotal);

  /// Jumlah porsi yang dipesan untuk satu menu (0 jika belum ada).
  int jumlahDari(String id) {
    for (final item in _items) {
      if (item.menu.id == id) return item.jumlah;
    }
    return 0;
  }

  bool get isEmpty => _items.isEmpty;

  /// Menambah satu porsi [menu]; jika sudah ada, jumlahnya bertambah.
  void tambah(MenuItem menu) {
    final index = _items.indexWhere((item) => item.menu.id == menu.id);
    if (index == -1) {
      _items.add(PesananItem(menu: menu, jumlah: 1));
    } else {
      final lama = _items[index];
      _items[index] = lama.copyWith(jumlah: lama.jumlah + 1);
    }
    notifyListeners();
  }

  /// Mengurangi satu porsi; baris dihapus jika jumlah mencapai 0.
  void kurangi(MenuItem menu) {
    final index = _items.indexWhere((item) => item.menu.id == menu.id);
    if (index == -1) return;
    final lama = _items[index];
    if (lama.jumlah <= 1) {
      _items.removeAt(index);
    } else {
      _items[index] = lama.copyWith(jumlah: lama.jumlah - 1);
    }
    notifyListeners();
  }

  /// Kosongkan seluruh pesanan.
  void hapusSemua() {
    _items.clear();
    notifyListeners();
  }
}

/// Halaman Pesanan: menampilkan menu yang dipesan beserta total harga.
///
/// Layout tetap rapi di HP portrait maupun landscape berkat:
/// - SafeArea di seluruh body,
/// - `maxLines` + `TextOverflow.ellipsis` pada semua teks panjang,
/// - total harga dibungkus `FittedBox` (menyusut, bukan overflow),
/// - daftar discroll sehingga berapapun ukurannya konten selalu muat.
class PesananScreen extends StatelessWidget {
  const PesananScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pesanan = context.watch<PesananController>();
    final theme = Theme.of(context);

    Widget isi;
    if (pesanan.isEmpty) {
      isi = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.receipt_long_outlined, size: 64),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'Belum ada pesanan.\nPilih menu lewat tab Menu dulu ya!',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge
                    ?.copyWith(color: theme.colorScheme.outline),
              ),
            ),
          ],
        ),
      );
    } else {
      isi = Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: pesanan.items.length,
              itemBuilder: (context, index) {
                final item = pesanan.items[index];
                return _BarisPesanan(
                  item: item,
                  onTambah: () => pesanan.tambah(item.menu),
                  onKurangi: () => pesanan.kurangi(item.menu),
                );
              },
            ),
          ),
          const Divider(height: 1),
          _PanelTotal(pesanan: pesanan),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan Saya')),
      body: SafeArea(child: isi),
    );
  }
}

/// Satu baris pesanan dengan tombol +/- jumlah.
class _BarisPesanan extends StatelessWidget {
  const _BarisPesanan({
    required this.item,
    required this.onTambah,
    required this.onKurangi,
  });

  final PesananItem item;
  final VoidCallback onTambah;
  final VoidCallback onKurangi;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.menu.nama,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    '${item.jumlah} x ${item.menu.hargaFormat}',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.outline),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    alignment: Alignment.centerLeft,
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Subtotal ${_formatRupiah(item.subtotal)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _TombolIkon(ikon: Icons.remove, onTap: onKurangi),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text('${item.jumlah}',
                  style: theme.textTheme.titleMedium),
            ),
            _TombolIkon(ikon: Icons.add, onTap: onTambah),
          ],
        ),
      ),
    );
  }
}

class _TombolIkon extends StatelessWidget {
  const _TombolIkon({required this.ikon, required this.onTap});

  final IconData ikon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 40,
      height: 40,
      child: IconButton.outlined(
        onPressed: onTap,
        icon: Icon(ikon, size: 18),
        style: IconButton.styleFrom(
          foregroundColor: theme.colorScheme.primary,
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
    );
  }
}

/// Panel total harga + tombol kosongkan di bawah daftar.
class _PanelTotal extends StatelessWidget {
  const _PanelTotal({required this.pesanan});

  final PesananController pesanan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Total Harga',
                    style: theme.textTheme.labelLarge
                        ?.copyWith(color: theme.colorScheme.outline)),
                const SizedBox(height: 2),
                FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _formatRupiah(pesanan.total),
                    style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.tonalIcon(
            onPressed: pesanan.isEmpty ? null : pesanan.hapusSemua,
            icon: const Icon(Icons.delete_sweep_outlined),
            label: const Text('Kosongkan'),
          ),
        ],
      ),
    );
  }
}

String _formatRupiah(int nilai) {
  final s = nilai.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'), (Match m) => '.');
  return 'Rp $s';
}
