# Saringan i'rab isim

Memilih isim yang kedudukan, label i'rab, dan harakat akhirnya saling cocok, untuk pelajaran berkunci `Disaring`: 5.3–5.6, 6.2, 6.4, 6.6, 6.8, 6.9, dan 6.10. Kedudukannya diambil dari [Quranic Treebank](../../data/sumber/README.md), sedangkan label i'rab dan teksnya dari `data/olahan/potongan.tsv`.

```
cd alat/irab-isim
npm ci            # pembaca arsip .rar
npm run susun     # menulis ulang kedua berkas
npm run periksa   # mencocokkan berkas dengan hasil penyaringan ulang
npm test
```

Jalankan `susun` lagi setiap kali `potongan.tsv` atau treebank berubah.

## Syarat lolos

1. **Label** i'rab di treebank dan di data morfologi sama.
2. **Harakat** akhirnya tampak dan sesuai label itu: dhammah untuk rafa', fathah untuk nashab, kasrah untuk jar. Hanya tanda asli. Mutsanna, jamak mudzakkar salim, harakat yang diperkirakan, kata yang bersambung ya mutakallim, dan tanda pengganti lain disisihkan.
3. **Kedudukan** di treebank menuntut i'rab yang sama, misalnya fa'il harus rafa'.
4. **Susunannya** mendukung kedudukan itu. Misalnya majrur harus tepat setelah huruf jar, fa'il harus setelah fi'il yang belum punya kata ganti pelaku, dan khabar إِنَّ yang didahului kata ganti seperti أَنتَ dilewati karena bisa dibaca dua cara.

Kalau ragu, katanya disisihkan. Akibatnya, sebagian yang disisihkan sebenarnya benar. Yang tidak ada di daftar lolos jangan dijadikan soal kedudukan.

Na't, ma'thuf, badal, hal, tamyiz, dan kedudukan lain di luar daftar di bawah tidak disaring di sini, karena di kurikulum contohnya dikurasi.

## Hasil

Dari 31.914 isim berlabel i'rab, 16.925 lolos dan 14.989 disisihkan.

| `kedudukan` | I'rab | Jumlah |
| --- | --- | --- |
| `majrur` (setelah huruf jar) | jar | 6.097 |
| `mudhaf-ilaih` | jar | 2.811 |
| `maful-bih` | nashab | 2.498 |
| `fail` | rafa' | 1.713 |
| `mubtada` | rafa' | 924 |
| `khabar` | rafa' | 916 |
| `isim-inna` | nashab | 688 |
| `khabar-inna` | rafa' | 423 |
| `khabar-kana` | nashab | 378 |
| `isim-kana` | rafa' | 268 |
| `naibul-fail` | rafa' | 209 |

`data/olahan/irab-isim.tsv`:

| Kolom | Isi |
| --- | --- |
| `lokasi` | Lokasi isimnya di `potongan.tsv` |
| `irab` | `rafa`, `nashab`, `jar` |
| `tanda` | `dhammah`, `fathah`, `kasrah` |
| `kedudukan` | Seperti di tabel atas. `isim-kana` dan `isim-inna` mencakup saudara-saudaranya |
| `pasangan` | Lokasi kata yang menentukannya: huruf jar, mudhaf, fi'il, mubtada, atau إِنَّ. Untuk mubtada, awal khabarnya, atau `-` kalau khabarnya tidak berupa satu kata yang tertulis |

`data/olahan/irab-isim-disisihkan.tsv` berisi `lokasi`, `label` asli di treebank, dan `alasan`. Kata yang disisihkan satu per satu beralasan `ditinjau: …`, dan daftarnya ada di `DITOLAK` di `saring.mjs`.

## Batasnya

- Aturan dan daftar pengecualiannya disusun Claude dengan membaca hasil saringan, bukan oleh ahli nahwu, dan belum dicocokkan dengan kitab i'rab. Yang dibaca: semua pasangan lema fi'il dengan fa'il, na'ibul fa'il, dan maf'ul bih, serta sebagian besar mubtada, khabar, kana, dan inna. Majrur dan mudhaf ilaih hanya contoh acak. Pemeriksaan ahli tetap di R1.
- Treebank dan data morfologi tidak sepenuhnya mandiri: fitur bentuk katanya sama persis. Kecocokan label keduanya bukan bukti kuat, jadi yang menentukan adalah harakat dan susunannya.
- Lolos saringan belum berarti cocok untuk sebuah pelajaran. Pemilih soal tetap harus menyaring menurut materi yang sudah diajarkan.
