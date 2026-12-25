/// Model satu soal kuis pengetahuan kampus.
class Soal {
  const Soal({
    required this.id,
    required this.kategori,
    required this.pertanyaan,
    required this.pilihan,
    required this.jawabanBenar,
  });

  final String id;

  /// Kategori soal: 'Fakultas', 'Fasilitas', atau 'Sejarah'.
  final String kategori;
  final String pertanyaan;

  /// Tepat empat pilihan jawaban.
  final List<String> pilihan;

  /// Indeks jawaban yang benar pada [pilihan] (0-3).
  final int jawabanBenar;
}
