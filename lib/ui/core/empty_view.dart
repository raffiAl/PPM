import 'package:flutter/material.dart';

/// Tampilan ketika daftar kosong.
class EmptyView extends StatelessWidget {
  final String pesan;

  const EmptyView({super.key, this.pesan = 'Belum ada data.'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.eco_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            pesan,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
