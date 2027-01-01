# Belajar Nahwu dan Sharaf

Aplikasi Flutter untuk belajar nahwu dan sharaf dari ayat al-Quran, dalam bahasa Indonesia. Gratis, tanpa AI di dalam aplikasi, dan bisa dipakai tanpa internet.

Status: uji coba. Tahap 1 sudah lengkap, Tahap 2 sudah terisi, dan Tahap 3 baru terisi sampai pelajaran 3.5.

- `kurikulum/kurikulum.json`: 111 pelajaran dalam 11 tahap
- `docs/keputusan.md`: keputusan yang berlaku di semua pekerjaan
- `docs/sumber-data.md`: sumber data al-Quran dan syarat pakainya
- `data/olahan/`: tabel semua kata al-Quran dengan jenis, akar, dan bentuknya
- `docs/acuan-desain.md`: gambar acuan tampilan dan cara membandingkannya dengan aplikasi
- `docs/gaya-dasar.md`: warna, huruf, tombol, dan kartu yang dipakai semua layar
- `docs/logo.md`: logo dan ikon aplikasi
- `docs/layar-penjelasan.md`: layar penjelasan dan cara membaca berkas pelajaran
- `docs/beranda.md`: Beranda, jalur belajar, dan aturan kata yang menyala
- `docs/sesi.md`: alur dari Beranda, penjelasan, cek paham, ringkasan, sampai latihan
- `docs/kemajuan.md`: kemajuan belajar yang disimpan di ponsel
- `docs/kerangka-latihan.md`: kerangka semua latihan dan cara menambah jenis baru
- `docs/putaran-latihan.md`: putaran latihan sesudah sesi, dan cara soalnya dipilih
- `CLAUDE.md`: aturan kerja untuk setiap sesi

## Menjalankan aplikasi

Perlu [Flutter](https://docs.flutter.dev/get-started/install) 3.50.4 atau yang lebih baru, dan Android SDK (terpasang bersama Android Studio).

1. Aktifkan **USB debugging** di ponsel Android, lalu sambungkan ke laptop dengan kabel.
2. Jalankan perintah ini di folder repo:

```sh
flutter pub get
flutter devices
flutter run
```

`flutter devices` harus menampilkan ponselnya. Kalau tidak, `flutter doctor` menunjukkan bagian yang belum siap. Selama `flutter run` berjalan, tekan `r` untuk memuat perubahan kode tanpa memasang ulang.

Sebelum membuka PR, jalankan `dart format .`, `flutter analyze`, dan `flutter test`.

Setiap PR menjalankan pemeriksaan yang sama di GitHub (`.github/workflows/periksa.yml`), ditambah `npm run periksa` dan `npm test` di setiap folder `alat/` dan perbandingan layar di `test/golden/` dengan desain. Versi Flutter-nya ditulis di berkas itu.

## APK

[Unduh APK terbaru](https://github.com/AnandaArdane/belajar-nahwu-sharaf/releases/tag/terbaru) untuk Android. Cara APK dibuat, ditandatangani, dan diberi nomor ada di `docs/rilis-apk.md`.

Penjelasan kaidah dan arti kata di kurikulum belum diperiksa ahli.

Kode berlisensi GPL-3.0 (lihat `LICENSE`). Data al-Quran mengikuti lisensi sumbernya masing-masing.
