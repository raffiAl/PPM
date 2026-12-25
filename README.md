# NusaKantin 🍜

Aplikasi menu kantin kampus sederhana yang mendemonstrasikan **desain responsif** dengan Flutter — tugas Sesi 10 _Membangun Aplikasi Responsif_.

| Ukuran layar                             | Kondisi lebar | Navigasi                          | Layout Menu                                     | Detail menu                   |
| ---------------------------------------- | ------------- | --------------------------------- | ----------------------------------------------- | ----------------------------- |
| **compact** (HP portrait)                | < 600 dp      | `NavigationBar` (bawah)           | `ListView.builder`                              | bottom sheet                  |
| **medium** (HP landscape / tablet kecil) | 600–839 dp    | `NavigationRail` (label terpilih) | grid `SliverGridDelegateWithMaxCrossAxisExtent` | bottom sheet                  |
| **expanded** (tablet)                    | ≥ 840 dp      | `NavigationRail` (label semua)    | grid + panel detail                             | panel samping (master-detail) |

## Fitur

- **Model `MenuItem`** (`id`, `nama`, `kategori`, `harga`, `deskripsi`) + format harga Rupiah.
- **Dua halaman** dalam satu shell navigasi adaptif: **Menu** dan **Pesanan** (dengan badge jumlah item).
- **Breakpoint** via `MediaQuery.sizeOf(context)` — compact < 600, medium 600–839, expanded ≥ 840 (`lib/ui/core/window_size.dart`).
- **`LayoutBuilder`** untuk panel detail menu yang ukurannya bergantung ruang induk (`MenuDetail`).
- **`Wrap`** untuk chip filter kategori (tidak pernah overflow saat teks diperbesar), **`SafeArea`** di seluruh halaman.
- **Anti-overflow**: `FittedBox` untuk harga/total, `maxLines` + `ellipsis`, `SingleChildScrollView` pada panel detail — aman pada ukuran teks sistem 200% dan HP landscape.
- **State management** dengan `provider` (`MenuViewModel`, `PesananController`).

## Struktur folder

```
lib/
├── main.dart
├── domain/
│   └── models/
│       └── menu_item.dart
├── data/
│   └── repositories/
│       └── menu_repository.dart
└── ui/
    ├── core/
    │   └── window_size.dart
    ├── menu/
    │   ├── menu_view_model.dart
    │   ├── menu_screen.dart
    │   └── widgets/
    │       ├── menu_list.dart
    │       ├── menu_grid.dart
    │       └── menu_detail.dart
    └── pesanan/
        ├── pesanan_screen.dart
        └── widgets/
            └── pesanan_view.dart
test/
└── widget/
    └── responsive_layout_test.dart
```

## Menjalankan

```bash
flutter pub get
flutter run            # HP / emulator
flutter test          # semua test
flutter analyze       # harus bersih
```

## Widget test

`test/widget/responsive_layout_test.dart` menguji layout di tiga ukuran dengan `tester.view.physicalSize`:

1. **HP (390×844)** → `NavigationBar` + `ListView` tampil.
2. **Tablet (1280×800)** → `NavigationRail` + `GridView` dengan `SliverGridDelegateWithMaxCrossAxisExtent` + panel detail samping.
3. **Alur pesanan**: tambah item → total harga benar.
4. **HP landscape + teks 200%** → tidak ada exception overflow.

```dart
tester.view.physicalSize = const Size(1280, 800);
tester.view.devicePixelRatio = 1.0;
// ... hapus di tearDown:
tester.view.reset();
```

## Screenshot

```bash
di folder screenshot
```
