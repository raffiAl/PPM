# NusaKas
Aplikasi pencatatan kas himpunan (pemasukan & pengeluaran) — Flutter.

## Fitur
- Melihat saldo, total pemasukan, total pengeluaran
- Menambah transaksi dengan validasi (nominal > 0, pengeluaran tidak boleh melebihi saldo)
- Menghapus transaksi dengan swipe (Dismissible)

## Struktur Project
```
nusa_kas/
├── lib/
│   ├── main.dart
│   ├── domain/
│   │   ├── kas_calculator.dart
│   │   └── models/
│   │       └── transaksi.dart
│   ├── data/
│   │   └── repositories/
│   │       └── transaksi_repository.dart
│   └── ui/
│       └── kas/
│           ├── kas_view_model.dart
│           ├── home_screen.dart
│           └── tambah_transaksi_screen.dart
├── test/
│   ├── unit/
│   │   └── kas_calculator_test.dart
│   └── widget/
│       └── tambah_transaksi_screen_test.dart
├── integration_test/
│   └── app_test.dart
├── pubspec.yaml
├── README.md
└── docs/
    └── screenshots/
```

## Menjalankan Aplikasi
```
flutter pub get
flutter run
```

## Menjalankan Test
```
flutter test
flutter test integration_test -d <device-id>
```

## Screenshot
### Halaman Utama (kosong)
![Home kosong](docs/screenshots/home-kosong.png)
### Halaman Utama (dengan transaksi)
![Home dengan transaksi](docs/screenshots/home-transaksi.png)
### Form Tambah Transaksi
![Form tambah](docs/screenshots/form-tambah.png)
### Validasi Form
![Validasi](docs/screenshots/form-validasi.png)
### Hasil flutter test
![flutter test](docs/screenshots/hasil-flutter-test.png)
### Hasil integration test
![integration test](docs/screenshots/hasil-integration-test.png)
