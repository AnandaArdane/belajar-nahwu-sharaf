# Saringan i'rab fi'il

Memilih mudhari' yang label i'rabnya bisa dipertanggungjawabkan, untuk pelajaran 7.1, 7.2, dan 7.3. Label di data morfologi disalin apa adanya di `data/olahan/potongan.tsv`, dan sebagian keliru. Misalnya `9:8:3` إِن يَظْهَرُوا۟ berlabel nashab, padahal إِنْ syarat menjazmkan.

```
cd alat/irab-fiil
npm run susun     # menulis ulang kedua berkas
npm run periksa   # mencocokkan berkas dengan hasil penyaringan ulang
npm test
```

Hanya memerlukan Node 20 ke atas. Jalankan `susun` lagi setiap kali `potongan.tsv` berubah.

## Syarat lolos

Tiga hal harus sepakat:

1. **Label** di sumber. Mudhari' tanpa label berarti rafa'.
2. **Tulisan akhirnya**: harakat, ada tidaknya nun, atau huruf 'illat yang dibuang (`bentuk.mjs`).
3. **'Amil** yang tepat di depannya (`amil.mjs`), menurut kaidah pelajaran 7.1 dan 7.3 di kurikulum.

Kalau tulisannya bisa dibaca dua cara, 'amilnya harus memastikan. Kalau tetap ragu, fi'il itu dilewati. Akibatnya, sebagian yang disisihkan sebenarnya benar. Yang tidak ada di daftar lolos jangan dijadikan soal i'rab.

Yang diperiksa hanya kecocokan ketiganya. Penjelasan kaidahnya tetap menunggu pemeriksa ahli (R1).

## Hasil

Dari 8.330 mudhari', 6.516 lolos: 5.083 rafa', 819 nashab, dan 614 jazm. Sisanya, 1.814, disisihkan beserta alasannya.

`data/olahan/irab-fiil.tsv`:

| Kolom | Isi |
| --- | --- |
| `lokasi` | Lokasi fi'ilnya di `potongan.tsv` |
| `irab` | `rafa`, `nashab`, `jazm` |
| `tanda` | `dhammah`, `fathah`, `sukun`, `sukun-kasrah` (sukun yang dibaca kasrah karena bertemu hamzah washal), `tsubut-nun` (nunnya tetap), `hadzf-nun` (nunnya dibuang), `hadzf-illat` (huruf 'illat dibuang), `taqdir` (harakatnya tidak tampak) |
| `khamsah` | `ya` untuk af'al khamsah (pelajaran 7.2) |
| `amil` | `an`, `lan`, `kay`, `hatta`, `lam`, `lam-juhud`, `fa-sababiyyah`, `lam-nafi` (لَمْ), `lamma`, `lam-amr`, `la-nahiyah`, atau `-` untuk rafa' |
| `lokasi_amil` | Lokasi 'amilnya di `potongan.tsv`, atau `-` |

`lam` berarti lam berkasrah yang menashabkan, bukan selalu bermakna “supaya”. Di 28:8, misalnya, maknanya akibat. Pilih contoh lam ta'lil satu per satu.

`data/olahan/irab-fiil-disisihkan.tsv` berisi `lokasi`, `label` di sumber, dan `alasan`:

| Alasan | Arti |
| --- | --- |
| `label-bentuk` | Label tidak cocok dengan tulisan akhirnya. Sebagian besar labelnya keliru, sebagian kecil karena huruf 'illatnya memang tidak ditulis, misalnya 89:4 يَسْرِ |
| `label-amil` | Label tidak cocok dengan 'amilnya. Termasuk أَنْ yang diikuti rafa', misalnya 57:29 |
| `mungkin-madhi` | Bisa juga madhi, atau berlabel mudhari' padahal madhi |
| `bentuk-ragu` | Tulisan akhirnya tidak cukup untuk memastikan |
| `amil-ragu` | Lebih dari satu 'amil mungkin, misalnya أَلَّا تَعْبُدُوا۟ |
| `tanpa-amil` | 'Amilnya tidak tepat di depannya, misalnya karena 'athaf atau jawab syarat |
| `syarat` | Fi'il syarat, dikurasi di pelajaran 7.4 |
| `mabni` | Bersambung nun para perempuan atau nun penguat |

Daftar label yang terbukti keliru, dikelompokkan menurut buktinya, ada di `saring.test.mjs`. Data sumbernya tidak diubah.
