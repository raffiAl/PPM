import '../../domain/models/tips_kebun.dart';
import '../services/kebun_rumah_service.dart';

/// Repository data informasi: tips berkebun.
class TipsKebunRepository {
  final KebunRumahService _service;

  List<TipsKebun> _semua = [];

  TipsKebunRepository({required KebunRumahService service})
      : _service = service;

  /// Mengambil data dari service dan menyimpannya di memori.
  Future<void> load() async {
    _semua = await _service.ambilTips();
  }

  /// Semua tips yang sudah dimuat.
  List<TipsKebun> get semua => List.unmodifiable(_semua);
}
