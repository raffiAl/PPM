# NusaKuis 🎓

Aplikasi kuis pengetahuan kampus **Universitas Nusa Putra** dengan umpan balik jawaban — tugas **Sesi 11: Flutter Animasi**. 15 soal nyata (3 kategori × 5 soal), bar waktu 15 detik per soal, dan lima jenis animasi yang bekerja bersama.

## Animasi yang diterapkan

| Teknik | Dipakai di | Detail |
|---|---|---|
| **`Hero`** | Kategori → Kuis (→ Hasil) | Ikon kategori "terbang" antar halaman; tag sama di kedua ujung |
| **`AnimatedContainer`** (implisit) | Pilihan jawaban | Warna kartu berubah: hijau = benar, merah = salah, 350 ms |
| **`AnimatedSwitcher`** | Angka skor | `key: ValueKey(skor)` — angka lama memudar keluar, baru meluncur masuk |
| **`AnimationController`** (eksplisit) | Bar waktu 15 detik | `SingleTickerProviderStateMixin`; `forward()` saat soal tampil, `stop()` saat menjawab, `dispose()` di dispose |
| **`TweenAnimationBuilder`** | Skor akhir | Menghitung naik 0 → skor akhir di Hasil Screen, 1200 ms |

Semua **durasi & kurva disimpan di satu file** `lib/ui/core/motion.dart`. Bila pengguna menonaktifkan animasi sistem (`MediaQuery.disableAnimationsOf(context) == true`), `Motion.durasi()` mengembalikan `Duration.zero` sehingga semua animasi dekoratif selesai instan. Satu-satunya yang tidak dinolkan adalah timer 15 detik — itu mekanisme permainan, bukan hiasan.

## Struktur folder

```
lib/
├── main.dart
├── domain/
│   └── models/
│       └── soal.dart
├── data/
│   └── repositories/
│       └── soal_repository.dart
└── ui/
    ├── core/
    │   └── motion.dart
    ├── kategori/
    │   └── kategori_screen.dart
    ├── kuis/
    │   ├── kuis_view_model.dart
    │   ├── kuis_screen.dart
    │   └── widgets/
    │       ├── pilihan_jawaban.dart
    │       └── bar_waktu.dart
    └── hasil/
        └── hasil_screen.dart
test/
└── widget/
    └── animasi_test.dart
tool/                        (bonus, bukan struktur wajib)
├── generate_visuals_test.dart   → penghasil screenshot & frame GIF
└── assemble_gif.py              → perakit GIF
docs/                           → screenshot + rekaman untuk README
```

## Menjalankan

```bash
flutter pub get
flutter run       # emulator / HP
flutter test      # 11 test (2 unit + 9 widget)
flutter analyze   # 0 error, 0 warning
```

Diuji dengan Flutter 3.50.3 / Dart 3.14.3. Pada Flutter 3.50, `package:flutter/material.dart` berstatus *deprecated info* (pengganti `material_ui`); project tetap memakai `material.dart` agar kompatibel dengan versi SDK yang lebih lama — analyzer hanya menampilkan info, bukan error.

## Widget test (`test/widget/animasi_test.dart`)

11 test — termasuk yang diminta instruksi: **memeriksa keadaan di tengah animasi dengan `tester.pump(Duration)`**:

1. Unit: repository — 3 kategori, 5 soal per kategori, jawaban valid.
2. Unit: ViewModel — skor benar/salah, waktu habis, soal berikutnya.
3. Kategori Screen menampilkan 3 kategori + 3 `Hero`.
4. **Tengah transisi Hero** (`pump(200ms)` dari 450 ms): kedua rute ada berdampingan.
5. **Tengah animasi warna** (`pump(175ms)` dari 350 ms): warna kartu = hasil interpolasi, bukan warna awal maupun hijau final.
6. Jawab salah: kartu terpilih merah + jawaban benar tetap hijau.
7. **Tengah transisi skor** (`pump(150ms)`): angka '0' (keluar) dan '10' (masuk) tampil bersamaan.
8. Bar waktu: `pump(3 detik)` → lebar ±77% (15 dtk), lalu membeku setelah menjawab (`stop()`).
9. Waktu 15 detik habis → umpan balik "Waktu habis!" + jawaban benar ditandai hijau.
10. **Tengah animasi hitung skor** (`pump(600ms)` dari 1200 ms): nilai di antara 0 dan 50, akhirnya tepat 50.
11. `disableAnimations: true` → `Duration.zero`, warna berubah instan tanpa animasi.

## Screenshot

Dirender langsung dari widget tree asli (via `tool/generate_visuals_test.dart`, bukan mockup) pada ukuran HP 390×844:

| Kategori Screen | Kuis Screen | Hasil Screen |
|---|---|---|
| ![Kategori](docs/screenshot_kategori.png) | ![Kuis](docs/screenshot_kuis.png) | ![Hasil](docs/screenshot_hasil.png) |

## Rekaman animasi

`docs/recording.gif` — memperlihatkan **Hero terbang** saat memilih kategori, **bar waktu 15 detik** menyusut, **warna kartu** berubah hijau/merah saat menjawab, **skor** berganti lewat AnimatedSwitcher, dan **skor akhir** menghitung naik:

![Rekaman animasi NusaKuis](docs/recording.gif)

Rekaman dihasilkan otomatis dari widget test yang memompa frame demi frame (`tester.pump`) lalu merangkainya menjadi GIF — aset dirender dari kode yang sama dengan aplikasi.

### Meregenerasi aset visual

```bash
flutter test tool/generate_visuals_test.dart   # → build/visuals/ (frame + screenshot)
python3 tool/assemble_gif.py                   # → docs/recording.gif
```

Tool otomatis memuat font Roboto & MaterialIcons dari cache SDK (`FLUTTER_ROOT`) supaya hasil rekaman sama dengan render perangkat; tanpa itu teks/ikon tampil sebagai kotak (perilaku bawaan `flutter_tester`).

## Sumber soal

Soal disusun dari sumber publik dan dapat diverifikasi:

- [Wikipedia — Universitas Nusa Putra](https://id.wikipedia.org/wiki/Universitas_Nusa_Putra) (sejarah 2002–2018, fakultas, prodi, mahasiswa asing)
- [nusaputra.ac.id](https://nusaputra.ac.id/id) & [Digital Library UNP](https://nusaputra.perpustakaan.co.id)
- Pemberitaan media lokal Sukabumi (akreditasi perpustakaan 2024)

## Checklist instruksi

- [x] Project Flutter `nusa_kuis` (instruksi 1)
- [x] Kuis pengetahuan kampus UNP + umpan balik jawaban (instruksi 2)
- [x] Model `Soal`: `id`, `kategori`, `pertanyaan`, `pilihan`, `jawabanBenar` (instruksi 3)
- [x] 3 halaman: Kategori (ikon `Hero`), Kuis (Hero tujuan, soal, 4 pilihan, skor, bar 15 dtk), Hasil (`TweenAnimationBuilder` + tombol ulang) (instruksi 4)
- [x] `AnimatedContainer` — hijau saat benar, merah saat salah (instruksi 5)
- [x] `AnimatedSwitcher` + `key: ValueKey(skor)` (instruksi 6)
- [x] `AnimationController` + `SingleTickerProviderStateMixin`: mulai saat soal tampil, `stop()` saat menjawab, `dispose()` di dispose (instruksi 7)
- [x] `motion.dart` — satu sumber durasi & kurva; nol saat `MediaQuery.disableAnimationsOf(context)` (instruksi 8)
- [x] Struktur folder persis instruksi (instruksi 9)
- [x] Semua animasi berjalan tanpa error — 11/11 test lulus, build sukses (instruksi 10)

## Pengumpulan

```bash
git init
git add .
git commit -m "Sesi 11: NusaKuis aplikasi kuis beranimasi"
git remote add origin https://github.com/<username>/nusa_kuis.git
git push -u origin main
```
