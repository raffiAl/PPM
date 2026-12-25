import '../../domain/models/soal.dart';

/// Sumber data soal. Semua soal disusun dari sumber publik resmi
/// (Wikipedia: Universitas Nusa Putra, nusaputra.ac.id, dan pemberitaan
/// media Sukabumi) — tidak ada jawaban yang dikarang.
class SoalRepository {
  const SoalRepository();

  /// Daftar kategori kuis.
  List<String> ambilKategori() => const ['Fakultas', 'Fasilitas', 'Sejarah'];

  /// Seluruh soal pada satu kategori (5 soal per kategori).
  List<Soal> ambilSoal(String kategori) {
    return switch (kategori) {
      'Fakultas' => _fakultas,
      'Fasilitas' => _fasilitas,
      'Sejarah' => _sejarah,
      _ => const <Soal>[],
    };
  }

  static const _fakultas = [
    Soal(
      id: 'fak-1',
      kategori: 'Fakultas',
      pertanyaan:
          'Hingga tahun 2023, Universitas Nusa Putra memiliki berapa fakultas?',
      pilihan: [
        '1 fakultas',
        '2 fakultas',
        '3 fakultas',
        '4 fakultas',
      ],
      jawabanBenar: 1,
    ),
    Soal(
      id: 'fak-2',
      kategori: 'Fakultas',
      pertanyaan:
          'Program studi Manajemen dan Akuntansi di UNP bernaung di bawah fakultas…',
      pilihan: [
        'Fakultas Teknik, Komputer, dan Desain',
        'Fakultas Bisnis dan Humaniora',
        'Fakultas Ilmu Sosial dan Politik',
        'Fakultas Ekonomi dan Bisnis',
      ],
      jawabanBenar: 1,
    ),
    Soal(
      id: 'fak-3',
      kategori: 'Fakultas',
      pertanyaan:
          'Program studi berikut yang TERDAPAT di Fakultas Teknik, Komputer, dan Desain UNP adalah…',
      pilihan: [
        'Ilmu Hukum',
        'Pendidikan Guru Sekolah Dasar',
        'Teknik Sipil',
        'Farmasi',
      ],
      jawabanBenar: 2,
    ),
    Soal(
      id: 'fak-4',
      kategori: 'Fakultas',
      pertanyaan: 'Program studi jenjang D3 yang tersedia di UNP adalah…',
      pilihan: [
        'D3 Akuntansi',
        'D3 Teknik Mesin',
        'D3 Keperawatan',
        'D3 Manajemen Informatika',
      ],
      jawabanBenar: 1,
    ),
    Soal(
      id: 'fak-5',
      kategori: 'Fakultas',
      pertanyaan: 'Program magister (S2) yang dibuka UNP sejak 2019 adalah…',
      pilihan: [
        'S2 Ilmu Komputer',
        'S2 Manajemen',
        'S2 Ilmu Hukum',
        'S2 Pendidikan Dasar',
      ],
      jawabanBenar: 0,
    ),
  ];

  static const _fasilitas = [
    Soal(
      id: 'fas-1',
      kategori: 'Fasilitas',
      pertanyaan:
          'Perpustakaan digital UNP yang menyediakan akses e-book "kapan saja dan di mana saja" bernama…',
      pilihan: [
        'Nusa e-Book',
        'Digital Library Nusa Putra',
        'Putra Knowledge Hub',
        'iPutra Library',
      ],
      jawabanBenar: 1,
    ),
    Soal(
      id: 'fas-2',
      kategori: 'Fasilitas',
      pertanyaan:
          'Pada 2024 perpustakaan UNP menjalani proses akreditasi demi memenuhi standar…',
      pilihan: [
        'internasional',
        'provinsi Jawa Barat',
        'nasional',
        'kawasan ASEAN',
      ],
      jawabanBenar: 2,
    ),
    Soal(
      id: 'fas-3',
      kategori: 'Fasilitas',
      pertanyaan: 'UNP terakreditasi internasional oleh lembaga bernama…',
      pilihan: [
        'AQAS',
        'AUN-QA',
        'FIBAA',
        'ABET',
      ],
      jawabanBenar: 0,
    ),
    Soal(
      id: 'fas-4',
      kategori: 'Fasilitas',
      pertanyaan:
          'Pada 2023 UNP mencatat sekitar 230 mahasiswa asing yang berasal dari…',
      pilihan: [
        '12 negara',
        '18 negara',
        '28 negara',
        '38 negara',
      ],
      jawabanBenar: 3,
    ),
    Soal(
      id: 'fas-5',
      kategori: 'Fasilitas',
      pertanyaan: 'Program internasional menyeluruh di UNP mencakup…',
      pilihan: [
        'kelas internasional di semua program studi',
        'kelas internasional hanya di prodi teknik',
        'penerimaan mahasiswa asing hanya untuk S2',
        'kampus cabang di luar negeri',
      ],
      jawabanBenar: 0,
    ),
  ];

  static const _sejarah = [
    Soal(
      id: 'sjr-1',
      kategori: 'Sejarah',
      pertanyaan:
          'Universitas Nusa Putra resmi berdiri sebagai universitas pada tanggal…',
      pilihan: [
        '2 Februari 2018',
        '17 Agustus 2017',
        '1 Juni 2019',
        '12 Oktober 2016',
      ],
      jawabanBenar: 0,
    ),
    Soal(
      id: 'sjr-2',
      kategori: 'Sejarah',
      pertanyaan: 'Sebelum menjadi universitas, kampus ini bernama…',
      pilihan: [
        'STMIK Nusa Putra',
        'STT Nusa Putra',
        'STIE Nusa Putra',
        'AKAD Nusa Putra',
      ],
      jawabanBenar: 1,
    ),
    Soal(
      id: 'sjr-3',
      kategori: 'Sejarah',
      pertanyaan: 'Sekolah Tinggi Teknologi (STT) Nusa Putra berdiri pada tahun…',
      pilihan: [
        '2002',
        '2004',
        '2007',
        '2010',
      ],
      jawabanBenar: 2,
    ),
    Soal(
      id: 'sjr-4',
      kategori: 'Sejarah',
      pertanyaan: 'Kampus Universitas Nusa Putra berada di kabupaten…',
      pilihan: [
        'Bandung',
        'Bogor',
        'Cianjur',
        'Sukabumi',
      ],
      jawabanBenar: 3,
    ),
    Soal(
      id: 'sjr-5',
      kategori: 'Sejarah',
      pertanyaan: 'Cikal bakal Nusa Putra pada 2002 bermula dari…',
      pilihan: [
        'bimbingan belajar siswa SMA',
        'warnet dan lembaga pelatihan komputer',
        'koperasi sekolah',
        'toko buku komputer',
      ],
      jawabanBenar: 1,
    ),
  ];
}
