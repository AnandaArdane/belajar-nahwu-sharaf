# Berkas sumber asli

Berkas di folder ini adalah salinan utuh dari situs resminya. Jangan diubah, termasuk akhir baris dan blok hak ciptanya. Data olahan disimpan di tempat lain.

| Berkas | Isi | Versi | Lisensi | Diunduh |
| --- | --- | --- | --- | --- |
| `tanzil/quran-uthmani.xml` | Teks al-Quran Uthmani, 114 surah dan 6.236 ayat | Tanzil 1.1 (Februari 2021) | CC BY 3.0 | 25 Desember 2026 dari [tanzil.net/download](https://tanzil.net/download/) |
| `tanzil/quran-data.xml` | Nama surah, jumlah ayat, juz, dan halaman | Metadata Tanzil 1.0 | CC BY | 25 Desember 2026 dari [tanzil.net](https://tanzil.net/res/text/metadata/quran-data.xml) |
| `quranic-corpus/quranic-corpus-morphology-0.4.txt` | Jenis kata, akar, dan bentuk untuk 128.219 potongan kata | Quranic Arabic Corpus 0.4 (2011) | GNU GPL, salinan harus utuh | 25 Desember 2026 dari [corpus.quran.com/download](https://corpus.quran.com/download/default.jsp) |
| `quranenc/indonesian_complex_v1.0.1-xml.1.xml` | Terjemahan Berbahasa Indonesia, Kompleks King Fahd: arti dan catatan kaki 6.236 ayat | 1.0.1 (26 Juni 2025) | Boleh diterbitkan ulang dengan syarat di bawah | 25 Desember 2026 dari [quranenc.com](https://quranenc.com/en/browse/indonesian_complex) |
| `quranic-treebank/Quranic.rar` | Kedudukan i'rab dan hubungan antarkata untuk 128.219 potongan kata, dalam `Quranic.csv` | Commit [`e791af7`](https://github.com/NoorBayan/Quranic/tree/e791af79b8e4f853610da455b87442cedec49118) | MIT, teksnya di `quranic-treebank/LICENSE` | 25 Desember 2026 dari [NoorBayan/Quranic](https://github.com/NoorBayan/Quranic) |

Pilihan saat mengunduh teks: jenis Uthmani, keluaran XML, dengan tanda waqaf, tanda sajdah, alif kecil, dan tatweel. Tanda rubu' hizb tidak disertakan. Basmalah pembuka 112 surah ada di atribut `bismillah`, bukan di teks ayat 1.

## Syarat pakai QuranEnc

Menurut [halaman API QuranEnc](https://quranenc.com/en/home/api), terjemahan boleh diunduh dan diterbitkan ulang asalkan:

- isinya tidak diubah, ditambah, atau dikurangi
- penerbit dan sumbernya (QuranEnc.com) disebut dengan jelas
- nomor versinya dicantumkan
- catatan tentang terjemahan disampaikan ke QuranEnc
- terjemahan diperbarui mengikuti versi terakhir
- tidak ada iklan yang tidak pantas di dekatnya

Keterangan di daftar API menyebut penerbit terjemahan ini Kementerian Agama, sedangkan judulnya "The Complex", yaitu Kompleks King Fahd. Repo ini mengikuti judulnya. Terjemahan Kementerian Agama ada sendiri di QuranEnc dengan kunci `indonesian_affairs`.

## Beda antara teks Tanzil dan data morfologi

Data morfologi dibuat dari Tanzil 1.0.2, sedangkan teks ayatnya memakai Tanzil 1.1. Jumlah katanya sama di 6.232 ayat dan berbeda di 4 ayat ini, karena Tanzil 1.1 menulis dua kata yang di data morfologi dihitung satu:

| Ayat | Tanzil 1.1 | Kata di data morfologi | Kata di Tanzil 1.1 |
| --- | --- | --- | --- |
| 2:181 | بَعْدَ مَا | 13 | 14 |
| 8:6 | بَعْدَ مَا | 11 | 12 |
| 13:37 | بَعْدَ مَا | 19 | 20 |
| 37:130 | إِلْ يَاسِينَ | 3 | 4 |

Di ayat itu nomor kata setelahnya bergeser satu. Perbandingan ini hanya menghitung jumlah kata, belum mencocokkan hurufnya. Tanda waqaf dan sajdah yang berdiri sendiri di teks Tanzil tidak dihitung sebagai kata.

Ada 208 baris morfologi dengan kolom `FORM` kosong. Semuanya kata ganti "ya" (`PRON:1S`) yang tidak tertulis, jadi bukan baris rusak.

## Memeriksa keutuhan

```
cd data/sumber && sha256sum -c SHA256SUMS
```

Kalau sebuah sumber merilis versi baru, ganti berkasnya, tabel di atas, dan `SHA256SUMS` dalam satu PR.
