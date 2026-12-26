# Bank soal

Soal tambahan untuk latihan setelah pelajaran selesai. Satu pelajaran satu berkas, namanya sama dengan id pelajaran. Menambah soal cukup dengan menambah isi di sini, tanpa mengubah kode.

```json
{ "format": 1, "id": "1.3", "latihan": [] }
```

Isi `latihan` sama bentuknya dengan `latihan` di [berkas pelajaran](../pelajaran/README.md), jadi layarnya tidak perlu dibuat dua kali. Jenis yang dipakai sekarang `arti-ayat` dan `pasang-arti`.

## Aturan tambahan

- `id` soal diawali `bank-` dan unik di semua berkas. Untuk `arti-ayat` namanya mengikuti letak katanya, misalnya `bank-2-12-6`. Id yang sudah dirilis tidak diganti.
- Soal hanya memakai kosakata yang sudah diajarkan sampai pelajaran itu.
- Kata yang sudah ditanyakan di pelajaran atau di berkas bank lain tidak ditanyakan lagi.
- Kunci `arti-ayat` selalu ditulis `{ "teks": …, "dari": […], "kutipan": … }`. `kutipan` disalin dari terjemahan ayatnya dan juga tampil di `alasan`.
- Satu ayat ditulis sekali di setiap latihan, paling panjang 36 huruf tanpa harakat dan spasi, dan setiap ayat dipakai.
- Tanda waqaf ikut di kata sebelumnya, dipisah spasi, sama persis dengan datanya. Potongan ayat sebaiknya berhenti di tanda waqaf atau di akhir ayat.

## Memeriksa

```
cd alat/bank
npm run periksa
npm test
```

Pemeriksa menolak berkas yang melanggar aturan di atas, ayat atau kutipan yang tidak sama dengan datanya, dan pengecoh yang juga benar, termasuk lewat arti lain seperti قَالَ yang berarti berkata atau berfirman.

Yang tidak bisa diperiksa mesin: apakah kutipannya memang menerjemahkan kata yang menyala. Itu dibaca satu per satu saat soalnya dibuat, dan perlu dibaca lagi untuk setiap soal baru.

## Jumlah soal

| Pelajaran | Di pelajaran | Di bank | Tersedia sampai di sini |
| --- | --- | --- | --- |
| 1.1 | 1 | 38 | 39 |
| 1.2 | 5 | 75 | 119 |
| 1.3 | 6 | 97 | 222 |
| 1.4 | 6 | 59 | 287 |
| 1.5 | 6 | 91 | 384 |
| 1.6 | 6 | 130 | 520 |
| 1.7 | 6 | 29 | 555 |
| 1.8 | 6 | 45 | 606 |
| 1.9 | 6 | 85 | 697 |
| 1.10 | 6 | 19 | 722 |

1.7 dan 1.10 paling sedikit karena kata barunya jarang ada di potongan ayat yang pendek. Karena itu 1.10 juga menanyakan kata dari pelajaran sebelumnya yang berakhiran kata ganti, misalnya قَلْبُهُۥ. Pengecohnya memakai akhiran yang sama, jadi yang diuji tetap arti katanya. Satu kata ditanyakan paling banyak 28 kali di seluruh bank, dan gabungan kata paling banyak 18 kali, supaya latihannya tidak dikuasai beberapa kata yang sering muncul.

## Yang sengaja tidak dipakai

- Terjemahannya bukan untuk kata itu, misalnya kata yang sama di kutipan ternyata menerjemahkan kata lain, atau katanya tidak diterjemahkan.
- مَن yang diterjemahkan “barang siapa”, karena arti itu tidak diajarkan.
- رَبِّ yang berarti seruan “Ya Tuhanku”, karena tulisannya tampak seperti Tuhan saja.
- رَبُّكِ untuk perempuan, karena yang diajarkan رَبُّكَ.
- Potongan yang salah dipahami kalau berdiri sendiri, misalnya ucapan orang musyrik.
- وَ yang tidak diterjemahkan “dan”, misalnya وَرَبِّنَا yang berarti “demi Tuhan kami”.
- Ayat yang hampir sama dengan soal lain di kata yang sama.

## Soal yang dibalik

`bisaDicari` di `alat/bank/periksa.mjs` memilih soal yang juga jelas kalau dibalik: artinya disebut, lalu katanya dicari di ayat. Sekarang ada 419. Syaratnya satu kata tanpa awalan, potongannya paling banyak 10 kata, artinya hanya sekali di terjemahan ayatnya, dan tidak ada kata lain di sana yang seartinya menurut kosakata. Kata depan yang artinya mirip, misalnya عَلَىٰ dan إِلَىٰ, tetap perlu dibaca ulang sebelum dipakai.
