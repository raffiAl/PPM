import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'ui/core/window_size.dart';
import 'ui/menu/menu_screen.dart';
import 'ui/menu/menu_view_model.dart';
import 'ui/pesanan/pesanan_screen.dart';

void main() {
  runApp(const NusaKantinApp());
}

class NusaKantinApp extends StatelessWidget {
  const NusaKantinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MenuViewModel()),
        ChangeNotifierProvider(create: (_) => PesananController()),
      ],
      child: MaterialApp(
        title: 'NusaKantin',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.green,
          // fontDefault besar membuat textScale otomatis membesar
          // proporsional saat pengguna menaikkan ukuran teks sistem.
          textTheme: Typography.material2021().black.apply(fontSizeFactor: 1.0),
        ),
        home: const NusaKantinShell(),
      ),
    );
  }
}

/// Kerangka aplikasi dengan navigasi adaptif:
/// - compact  : NavigationBar di bawah (HP portrait)
/// - medium   : NavigationRail compact (HP landscape / tablet kecil)
/// - expanded : NavigationRail dengan label (tablet)
class NusaKantinShell extends StatelessWidget {
  const NusaKantinShell({super.key});

  static const _halaman = <Widget>[
    MenuScreen(),
    PesananScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final ukuran = context.windowSize;
    // Judul + indeks halaman dikelola lewat navigator; setiap halaman
    // punya AppBar-nya sendiri, jadi shell cukup menyusun body.

    if (ukuran == WindowSize.compact) {
      return const _ShellHP(halaman: _halaman);
    }
    return _ShellLebar(ukuran: ukuran, halaman: _halaman);
  }
}

/// Shell untuk HP: NavigationBar di bawah + IndexedStack.
class _ShellHP extends StatefulWidget {
  const _ShellHP({required this.halaman});

  final List<Widget> halaman;

  @override
  State<_ShellHP> createState() => _ShellHPState();
}

class _ShellHPState extends State<_ShellHP> {
  int _indeks = 0;

  @override
  Widget build(BuildContext context) {
    final pesanan = context.watch<PesananController>();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _indeks,
          children: widget.halaman,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indeks,
        onDestinationSelected: (i) => setState(() => _indeks = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pesanan.items.isNotEmpty,
              label: Text('${pesanan.items.length}'),
              child: const Icon(Icons.receipt_long_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pesanan.items.isNotEmpty,
              label: Text('${pesanan.items.length}'),
              child: const Icon(Icons.receipt_long),
            ),
            label: 'Pesanan',
          ),
        ],
      ),
    );
  }
}

/// Shell untuk layar lebar: NavigationRail + IndexedStack.
class _ShellLebar extends StatefulWidget {
  const _ShellLebar({required this.ukuran, required this.halaman});

  final WindowSize ukuran;
  final List<Widget> halaman;

  @override
  State<_ShellLebar> createState() => _ShellLebarState();
}

class _ShellLebarState extends State<_ShellLebar> {
  int _indeks = 0;

  /// Ikon dengan badge jumlah item pesanan (dipakai rail & bar).
  static Widget _ikonBadge(PesananController pesanan, IconData ikon) {
    return Badge(
      isLabelVisible: pesanan.items.isNotEmpty,
      label: Text('${pesanan.items.length}'),
      child: Icon(ikon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pesanan = context.watch<PesananController>();
    final labelType = widget.ukuran == WindowSize.expanded
        ? NavigationRailLabelType.all
        : NavigationRailLabelType.selected;

    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            NavigationRail(
              selectedIndex: _indeks,
              onDestinationSelected: (i) => setState(() => _indeks = i),
              labelType: labelType,
              leading: const Icon(Icons.fastfood, size: 32),
              destinations: [
                const NavigationRailDestination(
                  icon: Icon(Icons.restaurant_menu_outlined),
                  selectedIcon: Icon(Icons.restaurant_menu),
                  // SDK 3.50: label bertipe Widget, bukan String.
                  label: Text('Menu'),
                ),
                NavigationRailDestination(
                  icon: _ikonBadge(pesanan, Icons.receipt_long_outlined),
                  selectedIcon: _ikonBadge(pesanan, Icons.receipt_long),
                  label: const Text('Pesanan'),
                ),
              ],
            ),
            const VerticalDivider(thickness: 1, width: 1),
            Expanded(
              child: IndexedStack(
                index: _indeks,
                children: widget.halaman,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
