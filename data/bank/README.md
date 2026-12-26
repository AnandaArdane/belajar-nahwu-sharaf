# Bank soal

Soal tambahan untuk latihan setelah pelajaran selesai. Satu pelajaran satu berkas, namanya sama dengan id pelajaran. Menambah soal cukup dengan menambah isi di sini, tanpa mengubah kode.

```json
{ "format": 1, "id": "1.3", "latihan": [] }
```

Isi `latihan` sama bentuknya dengan `latihan` di [berkas pelajaran](../pelajaran/README.md), jadi layarnya tidak perlu dibuat dua kali. Jenis yang dipakai sekarang `arti-ayat`, `pasang-arti`, `pilih-arab`, dan `cari-arti`.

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

| Pelajaran | Di pelajaran | Di bank | Dari arti ke kata Arab | Tersedia sampai di sini |
| --- | --- | --- | --- | --- |
| 1.1 | 1 | 59 | 21 | 60 |
| 1.2 | 5 | 127 | 52 | 192 |
| 1.3 | 6 | 169 | 72 | 367 |
| 1.4 | 6 | 99 | 40 | 472 |
| 1.5 | 6 | 158 | 67 | 636 |
| 1.6 | 6 | 210 | 80 | 852 |
| 1.7 | 6 | 45 | 16 | 903 |
| 1.8 | 6 | 70 | 25 | 979 |
| 1.9 | 6 | 117 | 32 | 1102 |
| 1.10 | 6 | 32 | 13 | 1140 |

Kolom “Dari arti ke kata Arab” sudah termasuk di kolom “Di bank”.

1.7 dan 1.10 paling sedikit karena kata barunya jarang ada di potongan ayat yang pendek. Karena itu 1.10 juga menanyakan kata dari pelajaran sebelumnya yang berakhiran kata ganti, misalnya قَلْبُهُۥ. Pengecohnya memakai akhiran yang sama, jadi yang diuji tetap arti katanya. Satu kata ditanyakan paling banyak 28 kali di seluruh bank, dan gabungan kata paling banyak 18 kali, supaya latihannya tidak dikuasai beberapa kata yang sering muncul.

## Yang sengaja tidak dipakai

- Terjemahannya bukan untuk kata itu, misalnya kata yang sama di kutipan ternyata menerjemahkan kata lain, atau katanya tidak diterjemahkan.
- مَن yang diterjemahkan “barang siapa”, karena arti itu tidak diajarkan.
- رَبِّ yang berarti seruan “Ya Tuhanku”, karena tulisannya tampak seperti Tuhan saja.
- رَبُّكِ untuk perempuan, karena yang diajarkan رَبُّكَ.
- Potongan yang salah dipahami kalau berdiri sendiri, misalnya ucapan orang musyrik.
- وَ yang tidak diterjemahkan “dan”, misalnya وَرَبِّنَا yang berarti “demi Tuhan kami”.
- Ayat yang hampir sama dengan soal lain di kata yang sama.

## Soal dari arti ke kata Arab

Dua jenis ini hanya ada di bank, jadi hanya muncul di putaran latihan dan di ulangan kalau pernah keliru.

- `pilih-arab`: artinya disebut, lalu kata Arabnya dipilih dari empat kata. Setiap kosakata ditanyakan di pelajaran yang mengajarkannya, lalu dua dan empat pelajaran sesudahnya dengan pengecoh lain.
- `cari-arti`: artinya disebut, lalu katanya diketuk di ayatnya. Asalnya soal `arti-ayat` di berkas yang sama.

Soalnya disusun dari data, bukan ditulis tangan. Setelah kosakata atau soal `arti-ayat` berubah, jalankan:

```
cd alat/bank
npm run susun
npm run periksa
```

Hasilnya selalu di akhir `latihan`, dan soal lain di berkas itu tidak disentuh. `npm test` menolak berkas yang berbeda dengan hasil penyusunnya. Karena letak kata menjadi id-nya, soal yang sudah dirilis tidak berganti id saat disusun ulang.

Pengecoh `pilih-arab` tidak boleh seartinya, termasuk pasangan yang bisa saling menggantikan seperti لِـ dan إِلَىٰ. Soal `cari-arti` hanya dibuat kalau katanya satu-satunya jawaban:

- satu kata tanpa awalan, di ayat yang utuh dan paling banyak 10 kata;
- terjemahannya paling panjang 160 huruf, dan artinya tertulis tepat sekali di sana;
- tidak ada kata lain di ayat itu yang seartinya, seakar, atau berdekatan artinya, misalnya عَلَىٰ di dekat إِلَىٰ.

`kenal` berisi kata lain di ayat itu yang ada di kosakata, dengan artinya di ayat itu. Kalau kata itu yang diketuk, artinya disebut hanya kalau pelajarannya sudah lulus. Selain itu penjelasannya memakai kalimat `belum`.

Aturannya ada di `alat/pelajaran/balik.mjs` dan `alat/bank/susun.mjs`.
