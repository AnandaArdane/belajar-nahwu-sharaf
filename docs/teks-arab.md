# Teks Arab

Semua teks Arab di layar memakai `TeksArab` di `lib/komponen/teks_arab.dart`. Satu kata dibagi menjadi potongan, dan potongan yang diberi `warna` tampil berwarna tanpa memutus sambungan hurufnya. Garis bawah atau latar tidak diperlukan.

- **Batas potongan.** Harakat selalu ikut hurufnya. Potongan yang diawali harakat ditolak saat debug dan di tes.
- **Font.** Kata bertanwin dhammah otomatis memakai Baloo Bhaijaan 2, teks dengan tanda baca al-Quran memakai Noto Sans Arabic, dan yang lain Readex Pro. Kalau desain memakai Baloo untuk kata lain, isi `huruf`.
- **Huruf gabungan.** Baloo menggambar lam-alif, dan huruf sebelum ya di akhir kata, sebagai satu gambar. Kalau batas warna jatuh di tengahnya, gabungan itu dimatikan untuk seluruh teks supaya warnanya tidak terbelah. Bentuk hurufnya jadi sedikit berbeda, tetapi tetap bersambung.

## Yang sudah diuji

- `test/sambungan_teks_arab_test.dart` mewarnai setiap huruf di semua kata Arab di kurikulum, satu per satu, dengan ketiga font. Gambarnya harus sama dengan kata yang tidak diwarnai.
- `test/teks_arab_test.dart` adalah tes golden halaman uji. Isinya di `test/data/teks_arab.json`.

## Tanda baca al-Quran

Readex Pro dan Baloo Bhaijaan 2 tidak punya tanda U+06D6 sampai U+06ED, misalnya bulatan kecil di ءَامَنُوا۟, wau kecil di لَّهُۥ, mim kecil di أَحَدٌۢ, dan tanda waqaf. Teks yang memuatnya memakai Noto Sans Arabic, juga kalau `huruf` diisi font lain.

Hurufnya sama untuk seluruh frasa atau ayat. Kalau satu ayat ditampilkan kata per kata, tentukan dulu hurufnya dari semua katanya, lalu berikan ke setiap `TeksArab`:

```dart
final huruf = HurufArab.untukFrasa(ayat.kata); // null kalau tidak ada tandanya
```

`TeksMenyala` dan `Kalimat` sudah melakukannya sendiri. `test/tanda_baca_test.dart` memastikan font yang dipilih punya semua karakter di kurikulum dan di seluruh teks al-Quran, dan mencocokkan bentuknya dengan papan TandaB di desain.

## Mencoba di ponsel

```sh
flutter run -t test/uji_ponsel.dart --dart-define=CONTOH="$(base64 < test/data/teks_arab.json | tr -d '\n')"
```
