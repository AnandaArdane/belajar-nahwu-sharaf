# Teks Arab

Semua teks Arab di layar memakai `TeksArab` di `lib/komponen/teks_arab.dart`. Satu kata dibagi menjadi potongan, dan potongan yang diberi `warna` tampil berwarna tanpa memutus sambungan hurufnya. Garis bawah atau latar tidak diperlukan.

- **Batas potongan.** Harakat selalu ikut hurufnya. Potongan yang diawali harakat ditolak saat debug dan di tes.
- **Font.** Kata bertanwin dhammah otomatis memakai Baloo Bhaijaan 2, yang lain Readex Pro. Kalau desain memakai Baloo untuk kata lain, isi `huruf`.
- **Huruf gabungan.** Baloo menggambar lam-alif, dan huruf sebelum ya di akhir kata, sebagai satu gambar. Kalau batas warna jatuh di tengahnya, gabungan itu dimatikan untuk seluruh teks supaya warnanya tidak terbelah. Bentuk hurufnya jadi sedikit berbeda, tetapi tetap bersambung.

## Yang sudah diuji

- `test/sambungan_teks_arab_test.dart` mewarnai setiap huruf di semua kata Arab di kurikulum, satu per satu, dengan kedua font. Gambarnya harus sama dengan kata yang tidak diwarnai.
- `test/teks_arab_test.dart` adalah tes golden halaman uji. Isinya di `test/data/teks_arab.json`.

## Tanda yang tidak ada di kedua font

Readex Pro dan Baloo Bhaijaan 2 tidak punya tanda U+06D6 sampai U+06ED, misalnya bulatan kecil di ءَامَنُوا۟, wau kecil di لَّهُۥ, dan mim kecil di أَحَدٌۢ. Tanda itu tampil sebagai kotak atau diganti font bawaan ponsel. Di kurikulum ada 34 kata seperti ini, yang pertama di pelajaran 2.5. Kata itu belum boleh ditampilkan sampai fontnya diputuskan. Scheherazade New punya semua tanda yang dipakai teks Tanzil.

## Mencoba di ponsel

```sh
flutter run -t test/uji_ponsel.dart --dart-define=CONTOH="$(base64 < test/data/teks_arab.json | tr -d '\n')"
```
