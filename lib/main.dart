/// Titik masuk aplikasi NusaKas.
library;

import 'package:flutter/material.dart';

import 'package:nusa_kas/ui/kas/home_screen.dart';
import 'package:nusa_kas/ui/kas/kas_view_model.dart';

void main() {
  final viewModel = KasViewModel();
  runApp(NusaKasApp(viewModel: viewModel));
}

/// Widget akar aplikasi NusaKas.
class NusaKasApp extends StatelessWidget {
  const NusaKasApp({super.key, required this.viewModel});

  final KasViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NusaKas',
      home: HomeScreen(viewModel: viewModel),
    );
  }
}
