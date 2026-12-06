/// Model data informasi: tips dan panduan berkebun.
class TipsKebun {
  final String id;
  final String judul;
  final String ringkasan;
  final String isi;
  final String kategori;
  final String tanggal;
  final int estimasiMenit;

  const TipsKebun({
    required this.id,
    required this.judul,
    required this.ringkasan,
    required this.isi,
    required this.kategori,
    required this.tanggal,
    required this.estimasiMenit,
  });

  factory TipsKebun.fromJson(Map<String, dynamic> json) {
    return TipsKebun(
      id: json['id'] as String,
      judul: json['judul'] as String,
      ringkasan: json['ringkasan'] as String,
      isi: json['isi'] as String,
      kategori: json['kategori'] as String,
      tanggal: json['tanggal'] as String,
      estimasiMenit: json['estimasiMenit'] as int,
    );
  }
}
