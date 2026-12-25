import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/menu_item.dart';
import '../pesanan/pesanan_screen.dart' show PesananController;
import 'menu_view_model.dart';
import 'widgets/menu_detail.dart';
import 'widgets/menu_grid.dart';
import 'widgets/menu_list.dart';
import '../core/window_size.dart';

/// Halaman Menu.
///
/// - compact  : daftar `ListView.builder`; detail muncul sebagai panel
///              modal di bagian bawah (bottom sheet) saat item ditekan.
/// - medium   : grid + tombol untuk membuka detail (masih satu kolom
///              konten, rail masih berupa NavigationRail compact).
/// - expanded : grid `SliverGridDelegateWithMaxCrossAxisExtent` di kiri
///              dan panel [MenuDetail] di kanan (master-detail).
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  // Menu yang sedang dipilih untuk ditampilkan di panel detail tablet.
  MenuItem? _menuTerpilih;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pastikan panel detail tablet tidak pernah kosong/kadaluarsa
    // setelah ganti kategori (pilih item pertama hasil filter).
    final vm = context.read<MenuViewModel>();
    _menuTerpilih ??= vm.menuPertama;
    if (_menuTerpilih != null &&
        !vm.menuTerfilter.any((m) => m.id == _menuTerpilih!.id)) {
      _menuTerpilih = vm.menuPertama;
    }
  }

  void _tambahKePesanan(MenuItem item) {
    context.read<PesananController>().tambah(item);
    final snackBar = SnackBar(
      content: Text('${item.nama} masuk pesanan'),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(milliseconds: 1200),
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }

  void _bukaDetailSheet(MenuItem item) {
    showModalBottomSheet<void>(
      context: context,
      // useSafeArea menjaga sheet tidak menutupi status bar,
      // dan scrollControlEnabled membuat sheet tetap muat saat
      // ukuran teks diperbesar.
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final pesanan = sheetContext.read<PesananController>();
        return FractionallySizedBox(
          // Maksimal 80% tinggi layar; sisa area tetap bisa ditekan
          // untuk menutup sheet.
          heightFactor: 0.8,
          child: MenuDetail(
            item: item,
            jumlahDiPesanan: pesanan.jumlahDari(item.id),
            onTambah: () {
              pesanan.tambah(item);
              if (sheetContext.mounted) Navigator.of(sheetContext).pop();
            },
          ),
        );
      },
    );
  }

  void _onItemTap(MenuItem item, WindowSize ukuran) {
    switch (ukuran) {
      // Di HP dan HP landscape (medium) detail dibuka sebagai bottom
      // sheet; hanya tablet (expanded) yang menampilkan panel di samping.
      case WindowSize.compact:
      case WindowSize.medium:
        _bukaDetailSheet(item);
      case WindowSize.expanded:
        setState(() => _menuTerpilih = item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MenuViewModel>();
    final ukuran = context.windowSize;
    final menu = vm.menuTerfilter;
    // Panel samping hanya relevan di expanded.
    final terpilih = _menuTerpilih ?? vm.menuPertama;
    final pesanan = context.read<PesananController>();

    final daftar = switch (ukuran) {
      WindowSize.compact => MenuList(
          menu: menu,
          menuTerpilih: null,
          onTap: (item) => _onItemTap(item, ukuran),
        ),
      _ => MenuGrid(
          menu: menu,
          menuTerpilih: terpilih,
          onTap: (item) => _onItemTap(item, ukuran),
        ),
    };

    final body = Column(
      children: [
        // Chip filter kategori memakai Wrap sehingga otomatis pindah ke
        // baris baru saat teks besar / lebar sempit — tidak pernah overflow.
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final k in vm.kategori)
                  ChoiceChip(
                    label: Text(k),
                    selected: vm.kategoriAktif == k,
                    onSelected: (_) => vm.pilihKategori(k),
                  ),
              ],
            ),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: switch (ukuran) {
            // expanded: master-detail dua kolom.
            WindowSize.expanded => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: daftar),
                  SizedBox(
                    width: 360,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: terpilih == null
                          ? const SizedBox.shrink()
                          : MenuDetail(
                              item: terpilih,
                              jumlahDiPesanan:
                                  pesanan.jumlahDari(terpilih.id),
                              onTambah: () => _tambahKePesanan(terpilih),
                            ),
                    ),
                  ),
                ],
              ),
            // medium: grid dua kolom, detail tetap via bottom sheet
            // (ruang horizontal masih terbatas karena rail memakan tempat).
            WindowSize.medium => MenuGrid(
                menu: menu,
                menuTerpilih: null,
                onTap: (item) => _onItemTap(item, ukuran),
              ),
            WindowSize.compact => daftar,
          },
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Menu Kantin')),
      body: SafeArea(
        // SafeArea memastikan konten tidak tertutup status bar/notch.
        child: body,
      ),
    );
  }
}
