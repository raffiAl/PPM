/// Model data utama: jadwal perawatan tanaman di kebun rumah.
class JadwalPerawatan {
  final String id;
  final String namaTanaman;
  final String kategori;
  final String hari;
  final String kegiatan;
  final String jam;
  final String catatan;

  const JadwalPerawatan({
    required this.id,
    required this.namaTanaman,
    required this.kategori,
    required this.hari,
    required this.kegiatan,
    required this.jam,
    required this.catatan,
  });

  factory JadwalPerawatan.fromJson(Map<String, dynamic> json) {
    return JadwalPerawatan(
      id: json['id'] as String,
      namaTanaman: json['namaTanaman'] as String,
      kategori: json['kategori'] as String,
      hari: json['hari'] as String,
      kegiatan: json['kegiatan'] as String,
      jam: json['jam'] as String,
      catatan: json['catatan'] as String,
    );
  }
}
