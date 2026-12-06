# Kebun Rumah

## 1. Nama aplikasi dan tema

Aplikasi ini bernama **Kebun Rumah** dengan tema hobi berkebun di rumah (urban gardening). Tema ini dipilih karena berkebun di rumah kembali populer tetapi jadwal perawatannya sering terlupakan, misalnya kapan tanaman harus disiram atau dipupuk. Aplikasi ini membantu penghobi mencatat jadwal perawatan per hari, mencentang tugas kebun yang sudah dikerjakan, dan membaca panduan berkebun singkat. Tema ini juga cocok untuk mendemokan tiga jenis data: jadwal terstruktur (data utama), daftar tugas yang berubah status (data aksi), dan artikel informasi (data informasi).

## 2. Tabel pemetaan

| Jenis data     | Model             | Keterangan                                                                                                                           |
| -------------- | ----------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| Data utama     | `JadwalPerawatan` | Jadwal perawatan tanaman per hari dan kategori (Sayur, Buah, Bunga, Herbal). Ditampilkan di halaman Jadwal dengan `SegmentedButton`. |
| Data aksi      | `TugasKebun`      | Tugas kebun yang bisa dicentang selesai/belum. Ditampilkan di halaman Checklist dengan `CheckboxListTile`.                           |
| Data informasi | `TipsKebun`       | Tips dan panduan berkebun. Ditampilkan di fitur Panduan Kebun.                                                                       |

## 3. Fitur buatan sendiri: Panduan Kebun

Panduan Kebun (`lib/ui/panduan/`) menampilkan kumpulan tips berkebun dari `TipsKebunRepository` dengan empat kemampuan:

1. **Pencarian judul**: kotak pencarian mencocokkan kata kunci dengan judul atau ringkasan tips, tanpa membedakan huruf besar/kecil.
2. **Filter kategori**: `FilterChip` untuk Semua, Penanaman, Perawatan, Hama, Panen, dan Tersimpan.
3. **Simpan tips**: tombol bookmark pada setiap kartu; jumlah tips tersimpan tampil pada chip Tersimpan.
4. **Rincian tips**: menyentuh kartu membuka rincian berisi `isi` lengkap tips.

Seluruh logika pencarian, filter, dan penyimpanan ada di `PanduanViewModel`, bukan di widget.

## 4. Arsitektur dan struktur folder

Aplikasi memakai arsitektur berlapis sesuai panduan resmi Flutter:

- **View** (`lib/ui/`): widget halaman. Hanya berbicara dengan ViewModel.
- **ViewModel** (`lib/ui/<halaman>/*_view_model.dart`): `ChangeNotifier` yang menyimpan keadaan halaman (`isLoading`, `error`) dan mengambil data lewat repository.
- **Repository** (`lib/data/repositories/`): menyimpan data di memori dan menyaringnya. Hanya berbicara dengan Service.
- **Service** (`lib/data/services/kebun_rumah_service.dart`): meniru panggilan server dengan `Future.delayed()` dan mengubah data contoh JSON menjadi model lewat `fromJson()`.

Alur data: View → ViewModel → Repository → Service. View tidak pernah memanggil Service secara langsung. Dependensi disediakan di `lib/config/dependencies.dart` dengan `MultiProvider` dan diambil dengan `context.read<T>()`.

Struktur folder `lib/`:

```
lib/
├── main.dart            # titik masuk aplikasi
├── app.dart             # MaterialApp
├── config/
│   └── dependencies.dart    # MultiProvider (Service + 3 Repository)
├── domain/
│   └── models/          # JadwalPerawatan, TugasKebun, TipsKebun
├── data/
│   ├── services/
│   │   └── kebun_rumah_service.dart
│   └── repositories/
│       ├── jadwal_perawatan_repository.dart
│       ├── tugas_kebun_repository.dart
│       └── tips_kebun_repository.dart
└── ui/
    ├── core/            # widget bersama (loading, error, empty)
    ├── shell/
    │   └── app_shell.dart   # NavigationBar + IndexedStack
    ├── home/            # Beranda (jadwal hari ini + tugas belum selesai)
    ├── jadwal/          # Jadwal (SegmentedButton 4 kategori)
    ├── checklist/       # Checklist (CheckboxListTile)
    └── panduan/         # Panduan Kebun (fitur buatan sendiri)
```

## 5. Cara menjalankan (ringkas)

1. Pastikan Flutter SDK stable 3.10 atau lebih baru terpasang.
2. Jalankan `flutter pub get` di folder project.
3. Jalankan `flutter run` dan pilih perangkat.

## 6. Screenshot

| Tampilan                              | Nama file                                   |
| ------------------------------------- | ------------------------------------------- |
| Tab Beranda                           | `screenshots/beranda.png` <img width="522" height="1027" alt="image" src="https://github.com/user-attachments/assets/c9cd67ff-ffb3-403c-8d46-0709c6ef3e52" />
                   |
| Tab Jadwal                            | `screenshots/jadwal.png`                    |
| Tab Checklist                         | `screenshots/checklist.png`                 |
| Tab Panduan                           | `screenshots/panduan.png`                   |
| Beranda sebelum sebuah item dicentang | `screenshots/beranda_sebelum_dicentang.png` |
| Beranda sesudah sebuah item dicentang | `screenshots/beranda_sesudah_dicentang.png` |

## 7. Hasil `flutter test`

Perintah `flutter test` dijalankan pada project ini (Flutter 3.50.2, Dart 3.14.2) dan seluruh 12 test lulus:

```
00:00 +0: loading test/data/repositories/tugas_kebun_repository_test.dart
00:00 +0: TugasKebunRepository toggle memicu notifyListeners dan memindahkan item ke daftar selesai
00:00 +1: TugasKebunRepository load memicu notifyListeners
00:00 +2: loading test/ui/app_smoke_test.dart
00:00 +2: aplikasi terbuka, empat tab bisa dipakai, checklist dan panduan bekerja
00:02 +3: loading test/ui/panduan/panduan_view_model_test.dart
00:02 +3: PanduanViewModel load() mengisi daftar tips dan mengembalikan isLoading menjadi false
00:02 +4: PanduanViewModel setKataKunci menyaring tips berdasarkan judul
00:02 +5: PanduanViewModel pilihKategori menyaring tips berdasarkan kategori
00:02 +6: PanduanViewModel toggleSimpan menyimpan tips dan filter Tersimpan hanya menampilkannya
00:02 +7: PanduanViewModel load() mengisi error ketika service dibuat dengan simulasiGagal
00:02 +8: loading test/domain/models/model_test.dart
00:03 +8: JadwalPerawatan fromJson membaca semua field dengan benar
00:03 +9: TugasKebun fromJson membaca semua field dengan benar
00:03 +10: TugasKebun copyWith mengubah sebagian field dan mempertahankan sisanya
00:03 +11: TipsKebun fromJson membaca semua field dengan benar
00:03 +12: All tests passed!
```

Test mencakup: 5 kasus wajib `PanduanViewModel`, 2 kasus `TugasKebunRepository`, 4 kasus model (`fromJson` dan `copyWith`), dan 1 widget test yang membuka aplikasi, berpindah keempat tab, mencentang tugas, dan mencari tips.

## 8. Teknologi yang dipakai

| Teknologi | Versi                                      |
| --------- | ------------------------------------------ |
| Flutter   | 3.50.2 (channel stable)                    |
| Dart      | 3.14.2                                     |
| provider  | 6.1.5+1 (batas `^6.1.2` di `pubspec.yaml`) |

Project ini hanya memakai satu package pihak ketiga (`provider`) dan menargetkan Flutter stable 3.10 sampai versi terbaru (`environment: sdk: '>=3.0.0 <4.0.0'`).
