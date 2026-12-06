/// Model data aksi: tugas kebun yang bisa dicentang selesai atau belum.
class TugasKebun {
  final String id;
  final String judul;
  final String prioritas;
  final String hari;
  final bool selesai;

  const TugasKebun({
    required this.id,
    required this.judul,
    required this.prioritas,
    required this.hari,
    required this.selesai,
  });

  factory TugasKebun.fromJson(Map<String, dynamic> json) {
    return TugasKebun(
      id: json['id'] as String,
      judul: json['judul'] as String,
      prioritas: json['prioritas'] as String,
      hari: json['hari'] as String,
      selesai: json['selesai'] as bool,
    );
  }

  TugasKebun copyWith({
    String? id,
    String? judul,
    String? prioritas,
    String? hari,
    bool? selesai,
  }) {
    return TugasKebun(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      prioritas: prioritas ?? this.prioritas,
      hari: hari ?? this.hari,
      selesai: selesai ?? this.selesai,
    );
  }
}
