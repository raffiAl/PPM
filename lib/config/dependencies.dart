import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/repositories/jadwal_perawatan_repository.dart';
import '../data/repositories/tips_kebun_repository.dart';
import '../data/repositories/tugas_kebun_repository.dart';
import '../data/services/kebun_rumah_service.dart';

/// Menyediakan Service dan ketiga Repository lewat [MultiProvider].
///
/// Layer di atasnya (ViewModel) mengambil dependensi dengan
/// `context.read<T>()`.
Widget buildDependencies({required Widget child}) {
  return MultiProvider(
    providers: [
      Provider<KebunRumahService>(
        create: (_) => KebunRumahService(),
      ),
      Provider<JadwalPerawatanRepository>(
        create: (context) => JadwalPerawatanRepository(
          service: context.read<KebunRumahService>(),
        ),
      ),
      ChangeNotifierProvider<TugasKebunRepository>(
        create: (context) => TugasKebunRepository(
          service: context.read<KebunRumahService>(),
        ),
      ),
      Provider<TipsKebunRepository>(
        create: (context) => TipsKebunRepository(
          service: context.read<KebunRumahService>(),
        ),
      ),
    ],
    child: child,
  );
}
