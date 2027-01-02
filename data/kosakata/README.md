# Kosakata

Kata yang diajarkan di setiap tahap, beserta artinya. Satu tahap satu berkas. Semua arti punya rujukan ke [arti ayat](../arti/README.md) dari QuranEnc.

```json
{
  "format": 1,
  "tahap": 1,
  "kata": [
    {
      "id": "li", "ar": "لِـ", "pelajaran": "1.3",
      "arti": [
        { "arti": "bagi", "lokasi": "1:2:2", "kutipan": "bagi Allah" },
        { "arti": "untuk", "lokasi": "6:162:7", "kutipan": "untuk Allah" }
      ]
    }
  ]
}
```

- `id` tidak diganti setelah dirilis, karena kemajuan pengguna disimpan dengan id ini.
- `ar` adalah tulisan yang diajarkan, tanpa harakat akhir kalau harakatnya berganti menurut kalimat.
- `pelajaran` adalah pelajaran pertama yang mengajarkan kata itu.
- `arti` yang pertama adalah arti utama untuk soal. Arti berikutnya muncul di terjemahan ayat lain, jadi jangan dijadikan pengecoh untuk kata yang sama.
- `lokasi` adalah `surah:ayat:kata`. Tanda waqaf yang berdiri sendiri tidak dihitung sebagai kata.
- `kutipan` disalin persis dari terjemahan ayat itu, termasuk salah ketik dan nomor catatan kakinya.

Ada kata yang artinya sama, misalnya نَاس dan إِنسَٰن (manusia), serta قَالَ dan يَقُولُ (berkata). Jangan menaruh keduanya dalam satu babak pasangkan arti, dan jangan memakai salah satunya sebagai pengecoh yang lain.

## Pilihan untuk Tahap 1

Kurikulum hanya menyebut "40 kata pertama" tanpa daftarnya. Isi `tahap-1.json` disusun dari kata-kata di kaidah dan contoh pelajaran 1.1–1.10, ditambah kata al-Fatihah 1–3 untuk penutup tahap. رَحْمَٰن dan ٱلْحَمْد tidak disebut di kurikulum, jadi keduanya ditempatkan dan dijelaskan di 1.4. أَمْوَٰل dan أَوْلَٰد ditempatkan di 1.7, karena baru dijelaskan di sana. Contoh ayatnya di 1.1 hanya untuk فِتْنَة.

Arti yang diganti atau dirujuk ke ayat lain, karena terjemahan ayat contohnya berbeda:

| Kata | Yang dipakai | Alasan |
| --- | --- | --- |
| لِـ | bagi | Kurikulum memakai "milik". Di al-Fatihah 2 terjemahannya "bagi Allah" |
| عِلْم | ilmu, dari 27:15 | Di 24:15 diterjemahkan "ketahui" |
| قَلَم | pena, dari 68:1 | Di 96:4 diterjemahkan "kalam" |
| قَالَ | berkata, dari 26:117 | Di 2:30 diterjemahkan "berfirman" karena yang berkata adalah Allah |
| وَجَدَ | mendapati, dari 93:7 | Di 28:23 diterjemahkan "menjumpai" |
| إِلَىٰ | ke, dari 37:140 | Di 73:15 diterjemahkan "kepada" |

## Kata Tahap 2

`tahap-2.json` berisi kata yang artinya dijelaskan di pelajaran Tahap 2 dan belum ada di Tahap 1: مِصْبَاح di 2.1, رَسُول dan قُرَيْش di 2.4, lalu setiap pelajaran 2.5 sampai 2.12.

- Kata ganti dan kata tunjuk yang artinya sama, misalnya هُوَ dan هِىَ, tidak boleh menjadi pilihan satu sama lain di latihan. Pemeriksa pelajaran menolaknya.
- عَيْن punya tiga arti: mata, mata air, dan sumber. Yang tampil di latihan mengikuti terjemahan ayatnya.

## Kata Tahap 3

`tahap-3.json` berisi kata yang artinya dijelaskan di Tahap 3 dan belum ada di tahap sebelumnya. Fi'il ditulis dengan bentuk yang pertama ditemui di pelajarannya, misalnya أَعْبُدُ di 3.1 dan ءَامَنُوا۟ di 3.3.

## Kata Tahap 4

`tahap-4.json` berisi kata di pelajaran 4.1 sampai 4.11 yang belum ada di tahap sebelumnya. Huruf yang menempel ditulis dengan tatwil, misalnya كَـ. مَا punya tiga arti, “tidak”, “apa yang”, dan “apa”, jadi yang tampil mengikuti terjemahan ayatnya. ٱلَّذِى dan ٱلَّتِى sama-sama berarti “yang”, jadi keduanya tidak boleh berada dalam satu babak. غَيْر punya tiga arti, “bukan”, “tidak”, dan “kecuali”, menurut terjemahan ayatnya.

## Kata Tahap 5

`tahap-5.json` berisi kata di pelajaran 5.1 sampai 5.13 yang belum ada di tahap sebelumnya. Isim yang akhirnya dibahas di pelajaran ditulis tanpa harakat akhir, misalnya خُسْر, supaya kartunya tidak memberi tahu jawaban i'rabnya. أَب diartikan “ayah” di 12:16 dan “bapak” di 80:35. صُحُف diartikan “kitab-kitab” di 87:19 seperti كُتُب, jadi keduanya tidak boleh menjadi pilihan satu sama lain. أَصْحَـٰب diartikan “tentara” di 105:1 dan “golongan” di 56:91.

## Kata Tahap 6

`tahap-6.json` berisi kata di pelajaran 6.1 sampai 6.12 yang belum ada di tahap sebelumnya. ٱلْـَٔاخِرَة ditulis dengan ال, karena di al-Quran kata ini selalu ber-ال. وَيْل diartikan “kecelakaan” menurut terjemahannya, sedangkan pelajaran kadang memakai “celakalah”. يَمْنَعُ diartikan “enggan”, yaitu enggan memberi, menurut terjemahan 107:7. رُوح diartikan “malaikat Jibril” menurut terjemahan 97:4.

## Kata Tahap 7

`tahap-7.json` berisi kata di pelajaran 7.1 sampai 7.5 yang belum ada di tahap sebelumnya. إِن yang berarti “jika” tidak dimasukkan, karena tulisan yang sama juga berarti “tidak” di 21:111 dan “sesungguhnya” di 37:56, sehingga artinya di bank soal bisa keliru.

## Kata Tahap 8

`tahap-8.json` berisi kata di pelajaran 8.1 sampai 8.14 yang belum ada di tahap sebelumnya. Tiga kata al-'Adiyat ditanyakan dulu di latihan 8.4 dan 8.11, lalu ditebak lagi dari akar dan wazannya di penutup. أَرْسَلَ di Tahap 5 mendapat arti kedua, “mengutus”, dari 9:33.

## Kata Tahap 9

`tahap-9.json` berisi kata di pelajaran 9.1 sampai 9.7 yang belum ada di tahap sebelumnya. Kata adh-Dhuha sudah ditanyakan di 9.1, 9.4, dan 9.5, lalu muncul lagi di penutup.

## Kata Tahap 10

`tahap-10.json` berisi kata di pelajaran 10.1 sampai 10.13 yang belum ada di tahap sebelumnya. مَتَـٰع memakai id `mataa`, supaya tidak tertukar dengan مَتَىٰ. Arti كُلّ di 10.9 dijelaskan di pelajarannya, karena berarti “semuanya” sebagai taukid dan “setiap” sebagai mudhaf.

## Kata Tahap 11

`tahap-11.json` berisi enam kata dari al-Kautsar, an-Nashr, dan al-'Ashr yang belum ada di tahap sebelumnya. Kata di 11.1, 11.2, 11.5, dan penutupnya sudah diajarkan semua.

## Memeriksa

```
cd alat/kosakata
npm run periksa
npm test
```

Pemeriksanya memastikan katanya ada di `lokasi`, `kutipan` ada di terjemahan ayat itu, dan `arti` ada di kutipannya. Apakah kutipan itu memang terjemahan kata tersebut tetap perlu dibaca manusia.
