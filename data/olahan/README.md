# Data olahan

Berkas di folder ini dibuat dari [`data/sumber`](../sumber/README.md) oleh `alat/kata`. Jangan diubah dengan tangan.

| Berkas | Isi |
| --- | --- |
| `kata.tsv` | 77.432 kata al-Quran, satu baris per kata |
| `potongan.tsv` | 128.219 potongan kata, misalnya وَ + إِيَّاكَ, satu baris per potongan |

```
cd alat/kata
npm run susun     # menulis ulang kedua tabel
npm run periksa   # mencocokkan tabel dengan sumbernya
npm test
```

Ketiganya hanya memerlukan Node 20 ke atas, tanpa memasang paket.

## Teks

Menyambung `teks` dan `tanda` semua kata dalam satu ayat, dipisah spasi, menghasilkan teks ayat Tanzil 1.1 yang sama persis. `npm run periksa` membuktikannya untuk 6.236 ayat. Jangan menormalkan Unicode-nya (NFC atau NFD), karena urutan harakatnya akan berubah. Basmalah pembuka surah tidak ada di tabel, kecuali yang menjadi ayat 1:1.

Huruf di data morfologi (Tanzil 1.0.2) dicocokkan satu per satu dengan Tanzil 1.1. Bedanya hanya cara menulis alif kecil, wawu kecil, ya kecil, nun kecil, dan hamzah di atas garis sambung (tatweel). Daftarnya ada di `BEDA_EJAAN` di `alat/kata/tabel.mjs`. Beda lain membuat penyusunan gagal.

Nomor kata mengikuti Tanzil 1.1. Kolom `asal` berisi nomor kata di data morfologi, dan hanya berbeda di tiga ayat:

- 2:181, 8:6, dan 13:37: بَعْدَ مَا ditulis dua kata, jadi nomor setelahnya bergeser satu.
- 37:130: إِلْ يَاسِينَ satu nama, jadi tetap satu kata yang memuat spasi. Nomornya tidak bergeser.

## Kolom

| Kolom | Isi |
| --- | --- |
| `lokasi` | `surah:ayat:kata`, dan `:potongan` di `potongan.tsv` |
| `teks` | Ejaan Tanzil. Kosong untuk 208 kata ganti “ya” yang tidak tertulis |
| `tanda` | Tanda waqaf atau sajdah setelah kata itu, atau `-` |
| `peran` | `awalan`, `inti`, atau `akhiran` |
| `jenis` | `isim`, `fiil`, `huruf`, atau `muqattaah` (huruf pembuka surah) |
| `kelas` | Tag asli, artinya ada di [daftar tag](https://corpus.quran.com/documentation/tagset.jsp) |
| `akar` | Huruf akar dipisah spasi. Hamzah ditulis ء |
| `lema` | Bentuk dasar kata. Angka di akhir membedakan lema yang tulisannya sama |
| `bentuk` | Pasangan `kunci=nilai` dipisah `;`, atau `-` |
| `asal` | Lokasi di data morfologi |

Di `kata.tsv`, `jenis`, `akar`, dan `bentuk` diambil dari inti katanya. 483 kata punya dua inti, misalnya عَمَّ, dan nilainya disambung `+`: `huruf+isim`.

### Akar

- `-` berarti kelasnya memang tidak dicari akarnya: huruf, kata ganti, kata tunjuk, “yang”, dan huruf pembuka surah.
- `?` berarti isim yang akarnya tidak dicantumkan sumber, kebanyakan nama orang dan tempat serta إِذَا dan إِذْ. Jangan dijadikan soal akar.

### Bentuk

| Kunci | Nilai |
| --- | --- |
| `waktu` | `madhi`, `mudhari`, `amr` |
| `bina` | `majhul` |
| `turunan` | `isim-fail`, `isim-maful`, `mashdar` |
| `wazan` | 2–12, nomor bentuk fi'il |
| `orang` | 1, 2, 3 |
| `jins` | `lk`, `pr` |
| `jumlah` | `satu`, `dua`, `banyak` |
| `tertentu` | `nakirah` |
| `irab` | `rafa`, `nashab`, `jar`, `jazm` |
| `saudara` | `inna`, `kana`, `kada` |

Hanya yang ditulis sumber yang dicantumkan. Menurut [penjelasan sumber](https://corpus.quran.com/documentation/morphologicalfeatures.jsp), fi'il tanpa `wazan` berarti bentuk I, tanpa `bina` berarti ma'lum, dan mudhari' tanpa `irab` berarti rafa'. Isim tanpa `jumlah` atau `tertentu` berarti sumber tidak menyebutnya, bukan berarti tunggal atau ma'rifah. `-` berarti sumber tidak memberi keterangan bentuk apa pun.

Label ini disalin dari sumber dan belum disaring. Hasil saringan i'rabnya ada di `irab-isim.tsv` ([penjelasan](../../alat/irab-isim/README.md)) dan `irab-fiil.tsv` ([penjelasan](../../alat/irab-fiil/README.md)).

## Satu hal yang tidak mengikuti sumber

Korpus menaruh semua kata tanya (`INTG`) dan kata syarat (`COND`) di kelompok partikel, sedangkan di nahwu sebagian besarnya isim. Di tabel ini hanya `jenis`-nya yang disesuaikan, sedangkan `kelas` tetap tag asli:

- Kata tanya: هَلْ dan أَ huruf, selain itu isim. Rujukan: kurikulum 4.8 dan [Mawdoo3](https://mawdoo3.com/تعريف_بأدوات_الاستفهام).
- Kata syarat yang menjazmkan: إِنْ huruf, dan مَنْ, مَا, مَهْمَا, serta أَيّ isim. Rujukan: [ad-Durar as-Saniyyah](https://dorar.net/arabia/486).
- لَوْ, لَوْلَا, dan أَمَّا tetap huruf seperti di korpus.
- حَيْثُ, أَيْنَ, إِذَا, dan ٱلَّذِينَ yang bertag syarat digolongkan isim, karena korpus sendiri menggolongkannya isim di ayat lain.

Golongannya ada di `TANYA_SYARAT` di `alat/kata/tag.mjs`. Lema baru yang belum terdaftar membuat penyusunan gagal, bukan ditebak.

Untuk kata lain, `jenis` mengikuti pengelompokan korpus apa adanya. Jenis لَمَّا (`T`, isim menurut korpus) perlu dirujuk dulu sebelum dijadikan soal.

## Lisensi

Kedua tabel turunan dari Tanzil (CC BY 3.0) dan Quranic Arabic Corpus (GNU GPL). Blok hak cipta keduanya disalin di awal setiap berkas dan tidak boleh dihapus.
