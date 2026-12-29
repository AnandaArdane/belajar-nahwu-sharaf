# Latihan ketuk bagian kata

`KetukTanda` di `lib/komponen/ketuk_tanda.dart` menampilkan satu soal `ketuk-tanda` dari berkas pelajaran. Bentuk datanya ada di `data/pelajaran/README.md`, dan pembacanya `LatihanKetukTanda` di `lib/data/ketuk_tanda.dart`. Urutan soal, kemajuan, dan pengulangan diurus [kerangka latihan](kerangka-latihan.md) lewat `Giliran`.

- **Potongan kata.** `bagian` ditulis tanpa garis sambung, persis seperti di ayat. `bagianTerpisah` di `teks_arab.dart` menambahkannya di layar kalau hurufnya memang bersambung, jadi بَيْ dari ٱلْبَيْتِ tampil sebagai ـبَيْـ.
- **Nama tanda** di bawah potongan yang benar diambil dari `nama` di `data/materi/syarat.json`.
- **Istilah** boleh diberi tautan di `alasan`, misalnya `{jar|jar}`, dan membuka ringkasannya setelah soal dijawab. Istilah yang tidak ditautkan di data ditautkan aplikasi. Tautan di `petunjuk`, `bukan`, dan `terlewat` ditolak pemeriksa.
- **Keliru** berarti pernah mengetuk bagian yang bukan tanda, atau memilih "Tidak ada tanda" padahal ada. Setelah keliru, tombolnya tetap "Kata berikutnya" di soal terakhir, karena soalnya masih akan diulang.

`test/ketuk_tanda_test.dart` membandingkan papan `LatKetuk`, `JLatKetuk`, dan `TPindai` (contohnya di `test/data/ketuk_istilah.json`), dan memainkan semua latihan ketuk di `data/` di layar 320 × 568 dengan huruf sampai dua kali lipat.

Untuk mencobanya di ponsel:

```sh
flutter run -t test/uji_ketuk_tanda.dart
```
