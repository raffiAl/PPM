import 'package:flutter/material.dart';

import '../core/motion.dart';
import '../hasil/hasil_screen.dart';
import '../kategori/kategori_screen.dart' show KategoriVisual;
import 'kuis_view_model.dart';
import 'widgets/bar_waktu.dart';
import 'widgets/pilihan_jawaban.dart';

/// Halaman kuis: satu soal aktif, empat pilihan, skor, dan bar waktu
/// 15 detik yang digerakkan [AnimationController] eksplisit.
///
/// Controller dikelola di State ini dengan [SingleTickerProviderStateMixin]:
/// - `forward()` dipanggil begitu soal tampil (initState / ganti soal),
/// - `stop()` dipanggil saat pengguna menjawab,
/// - `dispose()` selalu dipanggil di dispose() agar tidak bocor memori.
class KuisScreen extends StatefulWidget {
  const KuisScreen({super.key, required this.kategori});

  final String kategori;

  @override
  State<KuisScreen> createState() => _KuisScreenState();
}

class _KuisScreenState extends State<KuisScreen>
    with SingleTickerProviderStateMixin {
  late final KuisViewModel _vm;
  late final AnimationController _waktu;

  @override
  void initState() {
    super.initState();
    _vm = KuisViewModel(kategori: widget.kategori);
    _waktu = AnimationController(
      vsync: this,
      duration: Motion.waktuJawab,
    )..addStatusListener(_saatStatusWaktuBerubah);
    _waktu.forward(); // mulai begitu soal pertama tampil
  }

  void _saatStatusWaktuBerubah(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _vm.waktuHabis(); // 15 detik habis → dihitung gagal
    }
  }

  void _jawab(int pilihan) {
    // Bar waktu berhenti detik pengguna menekan jawaban.
    _waktu.stop();
    _vm.jawab(pilihan);
  }

  void _lanjut() {
    if (_vm.soalTerakhir) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => HasilScreen(
            kategori: widget.kategori,
            skor: _vm.skor,
            jumlahBenar: _vm.jumlahBenar,
            totalSoal: _vm.soal.length,
          ),
        ),
      );
      return;
    }
    _vm.soalBerikutnya();
    _waktu.forward(from: 0); // bar waktu baru untuk soal baru
  }

  @override
  void dispose() {
    _waktu.dispose(); // wajib: controller eksplisit harus dibuang
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        final theme = Theme.of(context);
        final soal = _vm.soalAktif;
        final sudahMenjawab = _vm.sudahMenjawab;
        final jawabanTepat = soal.pilihan[soal.jawabanBenar];

        return Scaffold(
          appBar: AppBar(title: Text('Kuis ${widget.kategori}')),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Header: ikon kategori (Hero tujuan) + skor ──
                  Row(
                    children: [
                      Hero(
                        tag: KategoriVisual.tagHero(widget.kategori),
                        child: CircleAvatar(
                          radius: 26,
                          backgroundColor:
                              KategoriVisual.warna(widget.kategori),
                          child: Icon(
                            KategoriVisual.ikon(widget.kategori),
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.kategori,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium),
                            Text(
                              'Soal ${_vm.indeks + 1} dari ${_vm.soal.length}',
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: theme.colorScheme.outline),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          Text('Skor',
                              style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.outline)),
                          // Angka skor berganti dengan AnimatedSwitcher;
                          // ValueKey(skor) membuat tiap nilai diperlakukan
                          // sebagai anak berbeda sehingga animasi berjalan.
                          AnimatedSwitcher(
                            duration: Motion.durasi(context, Motion.gantiSkor),
                            switchInCurve: Motion.kurvaSkor,
                            switchOutCurve: Motion.kurvaSkor,
                            transitionBuilder: (child, animasi) => FadeTransition(
                              opacity: animasi,
                              child: SlideTransition(
                                position: Tween(
                                  begin: const Offset(0, 0.5),
                                  end: Offset.zero,
                                ).animate(animasi),
                                child: child,
                              ),
                            ),
                            child: Text(
                              '${_vm.skor}',
                              key: ValueKey(_vm.skor),
                              style: theme.textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // ── Bar waktu 15 detik ──
                  BarWaktu(
                    animasi: _waktu,
                    totalDetik: Motion.waktuJawab.inSeconds,
                  ),
                  const SizedBox(height: 20),

                  // ── Kartu soal ──
                  Card(
                    elevation: 0,
                    color: theme.colorScheme.surfaceContainerLow,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        soal.pertanyaan,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(height: 1.4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Empat pilihan jawaban ──
                  for (var i = 0; i < soal.pilihan.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: PilihanJawaban(
                        index: i,
                        teks: soal.pilihan[i],
                        status: _vm.status,
                        terpilih: _vm.terpilih,
                        jawabanBenar: soal.jawabanBenar,
                        onTap: () => _jawab(i),
                      ),
                    ),
                  const SizedBox(height: 4),

                  // ── Umpan balik + tombol lanjut (muncul setelah menjawab) ──
                  // AnimatedSwitcher dipilih (bukan AnimatedCrossFade) karena
                  // tetap aman ketika durasi = Duration.zero saat pengguna
                  // menonaktifkan animasi sistem.
                  AnimatedSwitcher(
                    duration: Motion.durasi(context, Motion.umpanBalik),
                    switchInCurve: Motion.kurvaUmpanBalik,
                    switchOutCurve: Motion.kurvaUmpanBalik,
                    transitionBuilder: (child, animasi) =>
                        FadeTransition(opacity: animasi, child: child),
                    child: sudahMenjawab
                        ? Column(
                            key: const ValueKey('umpan-balik'),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                switch (_vm.status) {
                                  StatusJawab.benar => 'Benar! +10 poin',
                                  StatusJawab.salah =>
                                    'Salah. Jawaban benar: $jawabanTepat',
                                  StatusJawab.habis =>
                                    'Waktu habis! Jawaban benar: $jawabanTepat',
                                  StatusJawab.belum => '',
                                },
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: switch (_vm.status) {
                                    StatusJawab.benar =>
                                      PilihanJawaban.warnaBenar,
                                    _ => PilihanJawaban.warnaSalah,
                                  },
                                ),
                              ),
                              const SizedBox(height: 12),
                              FilledButton.icon(
                                onPressed: _lanjut,
                                icon: const Icon(Icons.arrow_forward),
                                label: Text(_vm.soalTerakhir
                                    ? 'Lihat Hasil'
                                    : 'Soal Berikutnya'),
                              ),
                            ],
                          )
                        : const SizedBox(
                            key: ValueKey('belum-menjawab'),
                            width: double.infinity,
                            height: 96,
                          ),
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
