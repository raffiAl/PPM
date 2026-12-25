import '../../domain/models/menu_item.dart';

/// Sumber data menu. Di aplikasi nyata class ini bisa diganti dengan
/// panggilan REST API atau database lokal tanpa mengubah UI sama sekali,
/// karena UI hanya bergantung pada kontrak (method) di bawah ini.
class MenuRepository {
  const MenuRepository();

  /// Seluruh daftar menu kantin (data dummy lokal).
  List<MenuItem> ambilSemuaMenu() {
    return const [
      MenuItem(
        id: 'm1',
        nama: 'Nasi Goreng Kampus',
        kategori: 'Makanan',
        harga: 15000,
        deskripsi:
            'Nasi goreng spesial dengan telur mata sapi, ayam suwir, '
            'dan acar segar. Porsi khusus mahasiswa yang sedang begadang '
            'menyelesaikan tugas.',
      ),
      MenuItem(
        id: 'm2',
        nama: 'Mie Ayam Bakso',
        kategori: 'Makanan',
        harga: 13000,
        deskripsi:
            'Mie ayam homemade dengan bakso sapi, sawi hijau, dan kuah '
            'kaldu gurih. Dilengkapi bawang goreng renyah.',
      ),
      MenuItem(
        id: 'm3',
        nama: 'Ayam Geprek Sambal Bawang',
        kategori: 'Makanan',
        harga: 17000,
        deskripsi:
            'Ayam krispi digeprek dengan sambal bawang level pedas '
            'sesuai request. Disajikan dengan nasi dan lalapan timun.',
      ),
      MenuItem(
        id: 'm4',
        nama: 'Sate Ayam 10 Tusuk',
        kategori: 'Makanan',
        harga: 18000,
        deskripsi:
            'Sate ayam dibakar arang, bumbu kacang kental, plus lontong. '
            'Cocok dibagi berdua atau dimakan sendiri saat lapar besar.',
      ),
      MenuItem(
        id: 'm5',
        nama: 'Es Teh Manis Jumbo',
        kategori: 'Minuman',
        harga: 5000,
        deskripsi:
            'Es teh manis ukuran jumbo 500 ml. Teman setia belajar di '
            'perpustakaan yang tak pernah mengecewakan.',
      ),
      MenuItem(
        id: 'm6',
        nama: 'Kopi Susu Gula Aren',
        kategori: 'Minuman',
        harga: 12000,
        deskripsi:
            'Espresso, susu segar, dan gula aren asli. Kafein yang tepat '
            'sebelum masuk kelas pagi atau begadang mengerjakan laporan.',
      ),
      MenuItem(
        id: 'm7',
        nama: 'Jus Alpukat Kental',
        kategori: 'Minuman',
        harga: 10000,
        deskripsi:
            'Alpukat mentega diblender tanpa air, dengan topping susu '
            'chocolate cokelat. Manis, kental, dan mengenyangkan.',
      ),
      MenuItem(
        id: 'm8',
        nama: 'Gorengan Miler Isi 3',
        kategori: 'Cemilan',
        harga: 6000,
        deskripsi:
            'Paket hemat tiga gorengan pilihan (bakwan, pisang, tahu '
            'isi). Digoreng dadakan selagi menunggu jam kos.',
      ),
      MenuItem(
        id: 'm9',
        nama: 'Roti Bakar Cokelat Keju',
        kategori: 'Cemilan',
        harga: 9000,
        deskripsi:
            'Roti bakar mentega dengan isian cokelat dan keju parut, '
            'dipanggang sampai harum. Disajikan hangat.',
      ),
      MenuItem(
        id: 'm10',
        nama: 'Kentang Goreng Pedas',
        kategori: 'Cemilan',
        harga: 11000,
        deskripsi:
            'Kentang goreng potong tebal dengan bumbu tabur level pedas '
            'manis. Pas buat ngemil sambil ngerjain tugas kelompok.',
      ),
    ];
  }

  /// Daftar kategori unik, dipakai untuk chip filter di Menu Screen.
  List<String> ambilKategori() {
    final kategori = ambilSemuaMenu().map((m) => m.kategori).toSet().toList();
    return ['Semua', ...kategori];
  }
}
