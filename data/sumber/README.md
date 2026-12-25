# Berkas sumber asli

Berkas di folder ini adalah salinan utuh dari situs resminya. Jangan diubah, termasuk akhir baris dan blok hak ciptanya. Data olahan disimpan di tempat lain.

| Berkas | Isi | Versi | Lisensi | Diunduh |
| --- | --- | --- | --- | --- |
| `tanzil/quran-uthmani.xml` | Teks al-Quran Uthmani, 114 surah dan 6.236 ayat | Tanzil 1.1 (Februari 2021) | CC BY 3.0 | 25 Desember 2026 dari [tanzil.net/download](https://tanzil.net/download/) |
| `tanzil/quran-data.xml` | Nama surah, jumlah ayat, juz, dan halaman | Metadata Tanzil 1.0 | CC BY | 25 Desember 2026 dari [tanzil.net](https://tanzil.net/res/text/metadata/quran-data.xml) |

Pilihan saat mengunduh teks: jenis Uthmani, keluaran XML, dengan tanda waqaf, tanda sajdah, alif kecil, dan tatweel. Tanda rubu' hizb tidak disertakan. Basmalah pembuka 112 surah ada di atribut `bismillah`, bukan di teks ayat 1.

## Memeriksa keutuhan

```
cd data/sumber && sha256sum -c SHA256SUMS
```

Kalau sebuah sumber merilis versi baru, ganti berkasnya, tabel di atas, dan `SHA256SUMS` dalam satu PR.
