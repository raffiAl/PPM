import 'package:flutter/material.dart';

/// Indikator loading di tengah halaman.
class LoadingView extends StatelessWidget {
  final String pesan;

  const LoadingView({super.key, this.pesan = 'Memuat data...'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(pesan),
        ],
      ),
    );
  }
}
