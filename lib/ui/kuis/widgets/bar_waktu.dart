import 'package:flutter/material.dart';

/// Bar waktu satu soal, digerakkan [AnimationController] eksplisit milik
/// [KuisScreen]. Controller berjalan 0 → 1 selama 15 detik; bar ini
/// menampilkan sisa waktu sebagai pecahan lebar (1 → 0) berwarna
/// hijau > 50%, oranye > 25%, merah di bawahnya.
class BarWaktu extends StatelessWidget {
  const BarWaktu({super.key, required this.animasi, required this.totalDetik});

  /// Animasi 0 → 1 yang dimiliki dan dikendalikan KuisScreen.
  final Animation<double> animasi;

  /// Total waktu menjawab dalam detik (15).
  final int totalDetik;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: animasi,
      builder: (context, _) {
        final sisa = 1 - animasi.value;
        final detikSisa = (sisa * totalDetik).ceil();
        final warna = sisa > 0.5
            ? const Color(0xFF2E7D32)
            : sisa > 0.25
                ? const Color(0xFFEF6C00)
                : const Color(0xFFC62828);

        return Column(
          children: [
            Row(
              children: [
                Icon(Icons.timer_outlined,
                    size: 18, color: theme.colorScheme.outline),
                const SizedBox(width: 6),
                Text('Sisa waktu',
                    style: theme.textTheme.labelMedium
                        ?.copyWith(color: theme.colorScheme.outline)),
                const Spacer(),
                Text(
                  '$detikSisa detik',
                  key: const ValueKey('detik-sisa'),
                  style: theme.textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 10,
                child: Stack(
                  children: [
                    Container(
                      key: const ValueKey('bar-waktu-latar'),
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
                    FractionallySizedBox(
                      key: const ValueKey('bar-waktu-isi'),
                      alignment: Alignment.centerLeft,
                      widthFactor: sisa,
                      child: Container(color: warna),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
