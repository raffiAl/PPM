import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../kuis_view_model.dart';

/// Satu kartu pilihan jawaban (A/B/C/D).
///
/// Kartu memakai [AnimatedContainer]: setelah pengguna menjawab, warna
/// berubah secara halus — hijau untuk jawaban benar, merah untuk pilihan
/// yang salah. Jawaban yang benar selalu ditandai hijau walaupun
/// pengguna memilih yang lain, dan pilihan lain kembali redup.
class PilihanJawaban extends StatelessWidget {
  const PilihanJawaban({
    super.key,
    required this.index,
    required this.teks,
    required this.status,
    required this.terpilih,
    required this.jawabanBenar,
    required this.onTap,
  });

  final int index;
  final String teks;
  final StatusJawab status;

  /// Indeks pilihan yang diketuk pengguna (null bila belum menjawab).
  final int? terpilih;
  final int jawabanBenar;
  final VoidCallback onTap;

  // Warna publik agar widget test bisa membandingkan state awal,
  // tengah, dan akhir animasi.
  static const Color warnaIdle = Color(0xFFECEFF1);
  static const Color warnaBenar = Color(0xFF2E7D32);
  static const Color warnaSalah = Color(0xFFC62828);

  Color get _warnaSekarang {
    if (status == StatusJawab.belum) return warnaIdle;
    final jawabanTepat = index == jawabanBenar;
    final pilihanSalah = index == terpilih && status == StatusJawab.salah;
    if (jawabanTepat) return warnaBenar;
    if (pilihanSalah) return warnaSalah;
    return warnaIdle;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sudahMenjawab = status != StatusJawab.belum;
    final berwarna = _warnaSekarang != warnaIdle;
    final jawabanTepat = sudahMenjawab && index == jawabanBenar;
    final pilihanSalah =
        sudahMenjawab && index == terpilih && status == StatusJawab.salah;

    return AnimatedContainer(
      key: ValueKey('pilihan-$index'),
      duration: Motion.durasi(context, Motion.pilihanJawaban),
      curve: Motion.kurvaPilihan,
      decoration: BoxDecoration(
        color: _warnaSekarang,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: sudahMenjawab ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: berwarna
                      ? Colors.white.withValues(alpha: 0.25)
                      : theme.colorScheme.primaryContainer,
                  child: Text(
                    String.fromCharCode(65 + index),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: berwarna
                          ? Colors.white
                          : theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    teks,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: berwarna ? Colors.white : theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                if (jawabanTepat)
                  const Icon(Icons.check_circle, color: Colors.white)
                else if (pilihanSalah)
                  const Icon(Icons.cancel, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
