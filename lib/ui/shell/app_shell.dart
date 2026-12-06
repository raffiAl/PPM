import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/tugas_kebun_repository.dart';
import '../checklist/checklist_screen.dart';
import '../home/home_screen.dart';
import '../jadwal/jadwal_screen.dart';
import '../panduan/panduan_screen.dart';

/// Kerangka navigasi: NavigationBar dengan empat tab dan badan IndexedStack.
///
/// Tab Checklist diberi badge jumlah tugas yang belum selesai. Badge ikut
/// berubah karena shell mendengarkan `TugasKebunRepository` lewat
/// [ListenableBuilder].
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _indeks = 0;

  /// Dipanggil Beranda untuk pindah ke tab Checklist.
  void _pindahKeChecklist() {
    setState(() {
      _indeks = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _indeks,
        children: [
          HomeScreen(onBukaChecklist: _pindahKeChecklist),
          const JadwalScreen(),
          const ChecklistScreen(),
          const PanduanScreen(),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: context.read<TugasKebunRepository>(),
        builder: (context, _) {
          final jumlah =
              context.read<TugasKebunRepository>().jumlahBelumSelesai;
          return NavigationBar(
            selectedIndex: _indeks,
            onDestinationSelected: (nilai) {
              setState(() {
                _indeks = nilai;
              });
            },
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Beranda',
              ),
              const NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month),
                label: 'Jadwal',
              ),
              NavigationDestination(
                icon: _IkonBadge(
                  ikon: Icons.checklist_outlined,
                  jumlah: jumlah,
                ),
                selectedIcon: _IkonBadge(
                  ikon: Icons.checklist,
                  jumlah: jumlah,
                ),
                label: 'Checklist',
              ),
              const NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: 'Panduan',
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Ikon dengan badge angka kecil di pojok kanan atas.
///
/// Badge disembunyikan ketika [jumlah] bernilai nol.
class _IkonBadge extends StatelessWidget {
  final IconData ikon;
  final int jumlah;

  const _IkonBadge({required this.ikon, required this.jumlah});

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    if (jumlah == 0) {
      return Icon(ikon);
    }
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(ikon),
        Positioned(
          right: -6,
          top: -6,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: skema.error,
              shape: BoxShape.circle,
            ),
            constraints: const BoxConstraints(
              minWidth: 18,
              minHeight: 18,
            ),
            child: Text(
              jumlah > 9 ? '9+' : '$jumlah',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: skema.onError,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                height: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
