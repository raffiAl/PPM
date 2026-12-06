import '../../domain/models/jadwal_perawatan.dart';
import '../../domain/models/tips_kebun.dart';
import '../../domain/models/tugas_kebun.dart';

/// Service yang meniru panggilan ke server.
///
/// Semua data contoh ditulis sebagai [Map] seperti JSON dari server, lalu
/// diubah menjadi model lewat `fromJson()`. Setiap pemanggilan method
/// menunggu [delay] terlebih dahulu agar meniru waktu tunggu jaringan.
class KebunRumahService {
  final Duration delay;
  final bool simulasiGagal;

  KebunRumahService({
    this.delay = const Duration(milliseconds: 700),
    this.simulasiGagal = false,
  });

  /// Mengambil daftar jadwal perawatan tanaman.
  Future<List<JadwalPerawatan>> ambilJadwal() async {
    await Future.delayed(delay);
    if (simulasiGagal) {
      throw Exception('Gagal terhubung ke server jadwal perawatan.');
    }
    return _dataJadwal
        .map((json) => JadwalPerawatan.fromJson(json))
        .toList();
  }

  /// Mengambil daftar tugas kebun.
  Future<List<TugasKebun>> ambilTugas() async {
    await Future.delayed(delay);
    if (simulasiGagal) {
      throw Exception('Gagal terhubung ke server tugas kebun.');
    }
    return _dataTugas.map((json) => TugasKebun.fromJson(json)).toList();
  }

  /// Mengambil daftar tips berkebun.
  Future<List<TipsKebun>> ambilTips() async {
    await Future.delayed(delay);
    if (simulasiGagal) {
      throw Exception('Gagal terhubung ke server tips kebun.');
    }
    return _dataTips.map((json) => TipsKebun.fromJson(json)).toList();
  }

  static const List<Map<String, dynamic>> _dataJadwal = [
    {
      'id': 'j01',
      'namaTanaman': 'Tomat Cherry',
      'kategori': 'Sayur',
      'hari': 'Senin',
      'kegiatan': 'Menyiram pagi',
      'jam': '06.30',
      'catatan': 'Siram di pangkal batang agar daun tidak basah.',
    },
    {
      'id': 'j02',
      'namaTanaman': 'Selada Hijau',
      'kategori': 'Sayur',
      'hari': 'Selasa',
      'kegiatan': 'Menyemprot kabut daun',
      'jam': '07.00',
      'catatan': 'Selada suka kelembapan, gunakan sprayer halus.',
    },
    {
      'id': 'j03',
      'namaTanaman': 'Jeruk Kasturi',
      'kategori': 'Buah',
      'hari': 'Selasa',
      'kegiatan': 'Memeriksa hama kutu daun',
      'jam': '16.00',
      'catatan': 'Periksa bagian bawah daun, bersihkan dengan kapas.',
    },
    {
      'id': 'j04',
      'namaTanaman': 'Melati Putih',
      'kategori': 'Bunga',
      'hari': 'Rabu',
      'kegiatan': 'Memberi pupuk cair',
      'jam': '08.00',
      'catatan': 'Cairkan pupuk kandang fermentasi dengan perbandingan 1:10.',
    },
    {
      'id': 'j05',
      'namaTanaman': 'Serai',
      'kategori': 'Herbal',
      'hari': 'Rabu',
      'kegiatan': 'Merapikan pelepah kering',
      'jam': '09.00',
      'catatan': 'Potong pelepah kuning agar tunas baru tumbuh lekas.',
    },
    {
      'id': 'j06',
      'namaTanaman': 'Cabai Rawit',
      'kategori': 'Sayur',
      'hari': 'Kamis',
      'kegiatan': 'Menyiram dan menggemburkan media',
      'jam': '06.30',
      'catatan': 'Cabai perlu media gembur, hati-hati dengan akar.',
    },
    {
      'id': 'j07',
      'namaTanaman': 'Mint',
      'kategori': 'Herbal',
      'hari': 'Kamis',
      'kegiatan': 'Memangkas ujung tunas',
      'jam': '07.30',
      'catatan': 'Pemangkasan ujung membuat mint makin rimbun.',
    },
    {
      'id': 'j08',
      'namaTanaman': 'Pepaya Calina',
      'kategori': 'Buah',
      'hari': 'Jumat',
      'kegiatan': 'Memberi pupuk kandang',
      'jam': '08.00',
      'catatan': 'Tabur pupuk kandang matang di sekeliling batang.',
    },
    {
      'id': 'j09',
      'namaTanaman': 'Mawar Mini',
      'kategori': 'Bunga',
      'hari': 'Jumat',
      'kegiatan': 'Memotong bunga layu',
      'jam': '16.00',
      'catatan': 'Potong di atas mata daun agar bunga baru muncul.',
    },
    {
      'id': 'j10',
      'namaTanaman': 'Kemangi',
      'kategori': 'Herbal',
      'hari': 'Sabtu',
      'kegiatan': 'Menyorek daun tua',
      'jam': '07.00',
      'catatan': 'Petik daun tua agar tunas muda tumbuh lebat.',
    },
    {
      'id': 'j11',
      'namaTanaman': 'Terong Ungu',
      'kategori': 'Sayur',
      'hari': 'Sabtu',
      'kegiatan': 'Memasang ajir batang',
      'jam': '09.00',
      'catatan': 'Ikat batang ke ajir agar tidak roboh saat berbuah.',
    },
    {
      'id': 'j12',
      'namaTanaman': 'Strawberry',
      'kategori': 'Buah',
      'hari': 'Minggu',
      'kegiatan': 'Membersihkan gulma sekitar pot',
      'jam': '08.00',
      'catatan': 'Gulma bersaing memperebutkan pupuk, cabut sampai akar.',
    },
    {
      'id': 'j13',
      'namaTanaman': 'Anggrek Bulan',
      'kategori': 'Bunga',
      'hari': 'Minggu',
      'kegiatan': 'Mengganti media serat kelapa',
      'jam': '10.00',
      'catatan': 'Ganti media bila sudah lapuk agar akar tidak busuk.',
    },
  ];

  static const List<Map<String, dynamic>> _dataTugas = [
    {
      'id': 't01',
      'judul': 'Menyiram semua pot sayur',
      'prioritas': 'Tinggi',
      'hari': 'Senin',
      'selesai': false,
    },
    {
      'id': 't02',
      'judul': 'Mencampur pupuk cair untuk bunga',
      'prioritas': 'Sedang',
      'hari': 'Selasa',
      'selesai': false,
    },
    {
      'id': 't03',
      'judul': 'Memeriksa daun jeruk dari kutu daun',
      'prioritas': 'Tinggi',
      'hari': 'Rabu',
      'selesai': false,
    },
    {
      'id': 't04',
      'judul': 'Menyiapkan media tanam untuk bibit baru',
      'prioritas': 'Sedang',
      'hari': 'Rabu',
      'selesai': false,
    },
    {
      'id': 't05',
      'judul': 'Mengangkat daun kering dari bedengan',
      'prioritas': 'Rendah',
      'hari': 'Kamis',
      'selesai': false,
    },
    {
      'id': 't06',
      'judul': 'Memeriksa perangkat capurah',
      'prioritas': 'Rendah',
      'hari': 'Jumat',
      'selesai': true,
    },
    {
      'id': 't07',
      'judul': 'Mengukur tinggi bibit tomat',
      'prioritas': 'Sedang',
      'hari': 'Jumat',
      'selesai': true,
    },
    {
      'id': 't08',
      'judul': 'Membersihkan alas pot di teras',
      'prioritas': 'Rendah',
      'hari': 'Sabtu',
      'selesai': true,
    },
  ];

  static const List<Map<String, dynamic>> _dataTips = [
    {
      'id': 's01',
      'judul': 'Cara mencegah kutu daun secara alami',
      'ringkasan':
          'Gunakan semprotan air sabun atau minyak nimbi agar kutu daun pergi tanpa racun kimia.',
      'isi':
          'Kutu daun sering menyerang tanaman muda seperti cabai dan tomat. '
          'Campurkan 1 sendok teh sabun cuci piring dengan 1 liter air, lalu '
          'semprotkan ke bagian bawah daun setiap tiga hari sekali. Alternatif '
          'lain adalah minyak nimbi yang mengganggu hormon kutu. Selalu coba '
          'dulu di satu daun dan tunggu sehari untuk memastikan daun tidak '
          'terbakar. Pangkas daun yang sudah parah agar hama tidak menyebar '
          'ke tanaman lain.',
      'kategori': 'Hama',
      'tanggal': '2026-11-02',
      'estimasiMenit': 5,
    },
    {
      'id': 's02',
      'judul': 'Memilih media tanam yang gembur untuk sayur',
      'ringkasan':
          'Kombinasi tanah, sekam bakar, dan pupuk kandang membuat akar sayur tumbuh sehat.',
      'isi':
          'Media tanam yang baik untuk sayuran daun adalah campuran tanah '
          'gembur, sekam bakar, dan pupuk kandang dengan perbandingan '
          '2:1:1. Sekam bakar menjaga drainase sehingga akar tidak tergenang, '
          'sementara pupuk kandang menyuplai hara. Uji media dengan '
          'menyiramkan air: jika air cepat meresap dan tidak menggenang, '
          'media sudah tepat. Ganti media setiap dua sampai tiga musim tanam '
          'agar hara tidak habis.',
      'kategori': 'Penanaman',
      'tanggal': '2026-11-05',
      'estimasiMenit': 10,
    },
    {
      'id': 's03',
      'judul': 'Jadwal menyiram yang benar di musim kemarau',
      'ringkasan':
          'Siram pagi hari sebelum pukul 08.00 agar tanaman tidak stres air saat siang.',
      'isi':
          'Penyiraman terbaik dilakukan pagi hari antara pukul 06.00 sampai '
          '08.00 karena tanaman punya waktu menyerap air sebelum matahari '
          'terik. Mengiring sore juga diperbolehkan, tetapi menghindari '
          'menyiram malam hari karena daun yang menginap basah mudah '
          'terserang jamur. Saat kemarau, tambah frekuensi penyiraman tetapi '
          'jaga volumenya: lebih baik menyiram banyak namun jarang daripada '
          'sedikit namun setiap jam, karena akar perlu kering untuk bernapas.',
      'kategori': 'Perawatan',
      'tanggal': '2026-11-12',
      'estimasiMenit': 5,
    },
    {
      'id': 's04',
      'judul': 'Panen sayur daun agar bisa tumbuh lagi',
      'ringkasan':
          'Petik daun luar terlebih dahulu agar titik tumbuh di tengah tetap hidup.',
      'isi':
          'Untuk selada, kemangi, dan bayam, panen dilakukan dengan memetik '
          'daun terluar satu per satu dan meninggalkan titik tumbuh di pusat '
          'tanaman. Dengan cara ini tanaman bisa dipanen ulang tiga sampai '
          'empat kali. Panen paling tepat pagi hari saat daun masih tegar '
          'dan kandungan airnya tinggi. Setelah panen, beri pupuk cair '
          'enceran tipis agar tanaman cepat menumbuhkan daun baru.',
      'kategori': 'Panen',
      'tanggal': '2026-11-18',
      'estimasiMenit': 6,
    },
    {
      'id': 's05',
      'judul': 'Membuat pupuk cair dari limbah dapur',
      'ringkasan':
          'Fermentasi kulit sayur dan sisa teh selama dua minggu jadi pupuk cair gratis.',
      'isi':
          'Kumpulkan kulit sayur, sisa kopi, dan kulit telur ke dalam wadah '
          'berpenutup. Tambahkan air hingga semua bahan terendam dan '
          'tutup rapat. Simpan di tempat teduh selama 10 sampai 14 hari, '
          'buka sebentar setiap dua hari untuk membuang gas. Setelah bau '
          'menjadi masam tapi tidak menyengat, saring cairannya. Encerkan '
          'satu gelas cairan dengan 10 gelas air sebelum disiramkan ke '
          'pangkal tanaman. Gunakan maksimal dua kali seminggu.',
      'kategori': 'Perawatan',
      'tanggal': '2026-11-20',
      'estimasiMenit': 15,
    },
    {
      'id': 's06',
      'judul': 'Menanam serai di pot bekas ember',
      'ringkasan':
          'Serai tumbuh subur di pot besar asalkan sinar matahari cukup dan drainase lancar.',
      'isi':
          'Serai adalah tanaman herbal paling mudah untuk pemula. Siapkan '
          'pot atau ember bekas setinggi minimal 30 cm, beri lubang di dasar '
          'agar air berlebih keluar. Isi dengan media tanah campuran sekam, '
          'lalu tanam batang serai segar yang akarnya sudah mulai tumbuh '
          'setelah direndam air dua hari. Letakkan di tempat yang mendapat '
          'matahari minimal lima jam. Panen dengan memotong batang di '
          'pangkal, sisakan tunas muda agar tumbuh lagi.',
      'kategori': 'Penanaman',
      'tanggal': '2026-11-25',
      'estimasiMenit': 12,
    },
    {
      'id': 's07',
      'judul': 'Mengusir semut yang menggembalikan kutu',
      'ringkasan':
          'Semut memindahkan kutu daun; oleskan lem di batang untuk memutus kemitraannya.',
      'isi':
          'Semut sering membawa kutu daun ke tanaman sehat karena menyukai '
          'madu yang dikeluarkan kutu. Untuk memutus aliansi ini, ikat batang '
          'tanaman dengan kapas berlem atau gel anti-semut khusus kebun. '
          'Bersihkan juga daun dari embun madu agar semut tidak tertarik '
          'kembali. Jika sarang semut ada di pot, siram dengan air campuran '
          'sedikit cuka agar semut pindah tanpa membunuh tanaman.',
      'kategori': 'Hama',
      'tanggal': '2026-11-28',
      'estimasiMenit': 8,
    },
    {
      'id': 's08',
      'judul': 'Tanda buah tomat siap dipetik',
      'ringkasan':
          'Warna merah merata dan mudah lepas dari tangkai adalah dua tanda utamanya.',
      'isi':
          'Tomat cherry siap panen ketika warnanya merah merata tanpa '
          'sisa hijau di pangkal, dan buah mudah lepas saat diputar pelan. '
          'Panen pagi hari sebelum panas agar buah tetap renyah. Jika burung '
          'sering memakan buah, panen setengah matang lalu masak di dalam '
          'rumah. Simpan tomat yang sudah dipetik di suhu ruang, jangan di '
          'kulkas, karena suhu dingin mengurangi rasa manisnya.',
      'kategori': 'Panen',
      'tanggal': '2026-12-01',
      'estimasiMenit': 4,
    },
  ];
}
