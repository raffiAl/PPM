/// Model data satu item menu kantin.
class MenuItem {
  const MenuItem({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.harga,
    required this.deskripsi,
  });

  final String id;
  final String nama;
  final String kategori;
  final int harga; // dalam Rupiah, tanpa pecahan
  final String deskripsi;

  /// Format harga menjadi "Rp 12.000" (pemisah ribuan dengan titik).
  String get hargaFormat {
    final s = harga.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'), (Match m) => '.');
    return 'Rp $s';
  }
}
