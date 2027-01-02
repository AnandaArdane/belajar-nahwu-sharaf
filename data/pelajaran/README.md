# Isi pelajaran

Satu pelajaran satu berkas, namanya sama dengan id di kurikulum. Menambah pelajaran cukup dengan menambah berkas di sini.

| Folder | Isi |
| --- | --- |
| `data/pelajaran/2.2.json` | Penjelasan, cek paham, ringkasan, dan latihan satu pelajaran |
| `data/penutup/tahap-1.json` | Ujian penutup satu tahap |
| `data/materi/bentuk.json` | Bentuk contoh yang bukan kutipan ayat, dan rujukan polanya |
| `data/materi/istilah.json` | Ringkasan istilah yang bisa diketuk, dan pelajaran yang mengajarkannya |
| `data/materi/syarat.json` | Syarat yang bisa ditanyakan di soal, dan pelajaran yang mengajarkannya |
| `data/materi/jalur.json` | Nama tahap dan pembagian pelajaran menjadi sesi, untuk jalur belajar |
| `data/materi/latihan.json` | Pilihan di menu Latihan, lihat [Pilihan latihan](../../docs/pilihan-latihan.md) |
| `data/materi/menyala.json` | Pelajaran yang menyalakan setiap kata surah di Beranda. Disusun otomatis oleh `alat/menyala` |
| `data/materi/surah.json` | Nama 114 surah untuk menampilkan letak ayat |

Semua berkas punya `"format": 1`. Contoh lengkapnya: [1.1](1.1.json) untuk pelajaran tentang arti kata, [2.2](2.2.json) serta [2.3](2.3.json) untuk satu sesi berisi dua pelajaran, dan [penutup Tahap 1](../penutup/tahap-1.json). Berkas di `alat/pelajaran/uji` hanya dipakai tes, bukan isi aplikasi.

## Memeriksa

```
cd alat/pelajaran
npm run periksa
npm test
```

Pelajaran Tahap 1 sampai 11 yang menjadi satu sesi sendiri juga dimainkan dari awal sampai selesai oleh `flutter test test/pelajaran_test.dart`, di layar biasa dan layar kecil.

Berkas ditolak kalau:

- katanya tidak sama persis dengan ayat di `lokasi`-nya, atau kata berharakat di dalam kalimat tidak ada di data
- soalnya memakai syarat, kosakata, atau istilah dari pelajaran yang lebih baru
- kuncinya tidak cocok dengan data, atau pengecohnya ternyata juga benar
- teksnya melewati batas panjang layar
- hasil penutupnya tidak cocok dengan latihannya, ayatnya, atau terjemahannya
- pembagian sesinya di `jalur.json` tidak cocok dengan kurikulum, atau latihannya bukan di pelajaran terakhir sesi
- ada bidang yang kurang, salah tulis, atau jenis yang belum terdaftar

Yang tetap perlu dibaca manusia: kebenaran penjelasan kaidah, `rujukan`, dan arti di `teks` yang ditulis sendiri.

## Satu pelajaran

| Bidang | Isi |
| --- | --- |
| `id`, `judul` | Sama dengan kurikulum. Tahap dan urutannya juga dibaca dari sana |
| `pendek` | Boleh tidak ada kalau `judul` paling panjang 25 huruf. Nama materi di atas garis kemajuan selama belajar dan latihan. Untuk sesi yang berisi beberapa pelajaran, nama untuk ringkasan dan latihannya ada di `jalur.json` |
| `sebutan` | Boleh tidak ada. Nama pendek di tombol yang membuka pelajaran ini, misalnya “tanwin” di “Lanjut ke tanwin” |
| `gambaran` | Penjelasan singkat, dua kalimat, paling panjang 125 huruf. Tampil di halaman setelah judul |
| `poin` | Tiga hal yang akan dipelajari, masing-masing paling panjang 35 huruf. Tidak boleh lebih tegas dari penjelasannya |
| `kata` | Boleh tidak ada. Kata di kartu penjelasan singkat. Kalau kosong, dipakai kata pertama di `langkah` |
| `warna` | `netral`, `isim`, `fiil`, atau `huruf` |
| `teori` | Halaman sebelum penjelasan: arti, ciri-ciri, lebih dalam, uraian, dan coba sendiri. Lihat [Teori](#teori) |
| `langkah` | Tiga penjelasan, masing-masing `judul`, `isi`, dan `visual` |
| `cek` | Cek paham, minimal 5 soal |
| `ringkasan` | Boleh tidak ada. `judul`, `baris`, `isi`, lalu `selain` dan `nanti` kalau perlu |
| `latihan` | Daftar latihan. Hanya diisi di pelajaran terakhir setiap sesi di `jalur.json`, misalnya 2.3 untuk sesi 2.2 dan 2.3 |

`id` pelajaran dan `id` soal tidak diganti setelah dirilis, karena kemajuan dan soal yang ditandai disimpan dengan id itu.

### Kata Arab

```json
{ "lokasi": "106:3:4", "teks": "ٱلْبَيْتِ", "bagian": ["ٱلْ", "بَيْتِ"], "tandai": [0] }
{ "kosakata": "kitab" }
{ "bentuk": "كِتَابُكُمْ" }
```

- `lokasi` adalah `surah:ayat:kata`, atau `surah:ayat:kata-kata` untuk frasa. `teks` disalin dari `data/olahan/kata.tsv`, bukan diketik, karena urutan harakatnya harus sama.
- `kosakata` adalah id di [`data/kosakata`](../kosakata/README.md). Tulisan, arti, dan letaknya diambil dari sana.
- `bentuk` hanya untuk `teori.uraian` dan `teori.coba`: bentuk contoh yang bukan kutipan ayat, misalnya satu kata dengan semua akhirannya. Wajib terdaftar di `data/materi/bentuk.json` dengan rujukan polanya. Kalau katanya ada di al-Quran dengan arti yang sama, pakai `lokasi`. Kartu `teori.arti` dan contoh istilah boleh memakainya hanya kalau alasannya ditulis di `tanpaAyat` di berkas itu, misalnya maf'ul ma'ah, yang contohnya di al-Quran diperselisihkan.
- `dari` hanya untuk kata dengan `lokasi`, di `langkah.visual` dan `ringkasan.baris`: daftar id kosakata yang membentuknya, misalnya `["nas"]` untuk ٱلنَّاسِ. Kalau salah satunya baru diajarkan di pelajaran itu, katanya diberi label “Baru”. Wajib diisi kalau pemeriksa menemukan kosakata baru di dalamnya. Isi `[]` kalau yang ditemukan bukan kosakata baru, misalnya رَبُّنَا di 1.8, yang sudah diajarkan utuh di 1.7.
- `bagian` memotong tulisannya, dan `tandai` menyebut nomor bagian yang diwarnai, mulai dari 0.
- `ayat` di latihan ditulis per kata: `{ "lokasi": "1:2", "kata": [...] }`. Tanda waqaf ikut di kata sebelumnya, dipisah spasi.

### Kalimat

- `{isim|isim}` adalah istilah yang bisa diketuk: id di `istilah.json`, lalu tulisannya. Hanya di `teori`, `langkah.isi`, `ringkasan.isi`, `ringkasan.nanti`, dan `alasan` soal `ketuk-tanda`, yang baru muncul setelah dijawab.
- Sebutan pertama setiap istilah Arab di kalimat `teori` (`arti.kartu.isi`, `arti.catatan`, `ciri.awas`, dan `dalam.isi`), `langkah.isi`, `ringkasan.isi`, dan `ringkasan.nanti` wajib ditautkan, dan istilah yang tampil wajib punya ringkasan. Di penjelasan jawaban, tulis istilahnya biasa saja. Aplikasi menautkannya sendiri setelah soal dijawab.
- Istilah yang belum diajarkan hanya boleh muncul sebagai tautan seperti itu, karena ringkasannya bisa langsung dibuka. Di soal yang belum dijawab tidak boleh sama sekali.
- `{kunci}`, `{pilihan}`, `{kata}`, dan `{katanya}` diisi aplikasi saat soal dijawab. Huruf pertama kalimat dibesarkan.

### Menulis penjelasan

Pembaca harus paham maksudnya tanpa menebak. Caranya mengikuti kitab an-Nahwu al-Wadhih dan al-Ajurrumiyyah:

- Contohnya dulu, nama istilahnya belakangan.
- Jelaskan apa yang terbayang oleh pendengar. “Seorang rasul” belum jelas rasul yang mana, bukan “belum tertentu”.
- Munculkan pertanyaannya, lalu jawab: “Nama siapa? Kata kedua menjawabnya: Allah.”
- Beri alasannya, dan cara mengujinya sendiri.
- Hindari kiasan seperti “bergeser”, dan rujukan yang tidak disebut seperti “keduanya” atau “juga termasuk”.
- Alasan jawaban harus menjelaskan jawaban itu, bukan ciri yang juga dimiliki pilihan lain.

### Visual

| `jenis` | Isi |
| --- | --- |
| `kata` | `kata` |
| `daftar` | 3 `baris` berisi `kata`, dan `label` kalau bukan letak ayatnya |
| `banding` | 2 `baris` berisi `label` dan `kata` |
| `geser` | `kata`, dan 2 `baris` berisi `label` dan `teks` |

## Teori

Tampil di setiap pelajaran sebelum `langkah`. Bahasanya untuk pemula: kalimat pendek, contoh sehari-hari dulu, dan istilah hanya kalau perlu.

| Bidang | Isi |
| --- | --- |
| `arti.kartu` | Satu atau dua: `nama` istilahnya, `kata` contoh, `arti` satu kalimat (75 huruf), dan `isi` (115 huruf) |
| `arti.catatan` | Alasan materinya perlu diketahui, setelah tulisan "Kenapa perlu tahu?" |
| `ciri.grup` | Satu atau dua kelompok berisi `judul` dan `baris`, semuanya paling banyak empat baris. Setiap baris punya `teks`, `ket`, dan `kata` |
| `ciri.awas` | Yang sering keliru, setelah tulisan "Awas:" |
| `dalam` | `judul`, `isi`, dua sampai lima `baris`, dan `rujukan`. Baris tanpa `kata` berarti baru dipelajari nanti |
| `uraian` | Penjelasan panjang, satu halaman masing-masing. Lihat di bawah |
| `coba` | `jenis`, `judul`, dan dua atau tiga `ronde` yang dijawab dengan mengetuk. Tidak dinilai |

Setiap ronde berisi `minta`, `ajak` (petunjuk sebelum diketuk), `salah` (petunjuk kalau keliru), lalu `nama`, `kata`, dan `isi` yang tampil setelah benar. Jenisnya:

- `ubin`: dua, tiga, empat, atau enam `ubin` berisi `teks`, `kata`, atau keduanya, dan `benar` berisi nomor semua yang benar. Ronde kedua tanpa `ubin` memakai ubin ronde pertama. Kalau `syarat` diisi, `benar` dicocokkan dengan data ayat.
- `kitab`: enam gambar kitab. Di ronde pertama semuanya benar, dan di ronde kedua hanya kitab yang tadi dipilih.

Jenis `uraian`:

| `jenis` | Isi |
| --- | --- |
| `bayangan` | Perbandingan dengan kebiasaan sehari-hari. `isi` berupa daftar paragraf. Wajib ada |
| `dasar` | Penjelasan sebelum contoh. `isi` berupa daftar paragraf, dan `baris` kalau ada yang perlu dikenalkan satu per satu |
| `tabel` | `isi`, lalu `grup` berisi `nama` (boleh tidak ada) dan `baris`. Setiap baris punya `nama`, `arti`, `kata`, dan `baca`. Sebelumnya harus ada `dasar` |
| `langkah` | `isi`, dan `baris` yang dinomori aplikasi |
| `bedah` | `isi`, `ayat`, `baris` berisi `arti`, `baca`, dan `kata`, lalu `penutup`. Wajib ada, dan katanya harus dari `ayat` itu |
| `keliru` | `baris` berisi `salah` dan `benar`. Wajib ada |

Setiap halaman harus muat tanpa digulir di 390 × 844. Tabel yang panjang dibagi menjadi beberapa halaman. Kaidahnya dicocokkan dengan kitab yang disebut di `dalam.rujukan`. Jenis baru didaftarkan di `URAIAN` di `alat/pelajaran/teori.mjs`, `_uraian` di `lib/data/teori.dart`, dan `IsiUraian`.

Jenis coba baru didaftarkan di `COBA` di `alat/pelajaran/teori.mjs` dan `_jenis` di `lib/data/teori.dart`.

## Cek paham

`tanya`, `benar`, `salah`, `lulus`, dan `soal` dengan 4 `pilihan`. `jawab` adalah nomor pilihan yang benar, mulai dari 0.

| `jenis` | Soal | Penjelasan setelah dijawab |
| --- | --- | --- |
| `pilih-kata` | Pilihannya kata dari ayat | Benar: `benar`, lalu `alasan` soal. Keliru: `alasan` pilihan itu atau `salah`, lalu `benar` |
| `pilih-arti` | `kata` adalah id kosakata, pilihannya arti | Benar: `benar`, lalu `alasan` soal. Keliru: `benar`, lalu `alasan` pilihan itu atau `salah` |

Kunci `pilih-kata` berasal dari `syarat`, yang dihitung dari tabel kata, atau dari `rujukan` kalau dipilih sendiri. Pelajaran yang `kunci`-nya `Otomatis` di kurikulum wajib memakai `syarat`. Dengan `rujukan`, pilihannya boleh gabungan dua kata, misalnya benda dan sifatnya di 2.12. Dengan `syarat`, gabungan dua kata hanya boleh untuk `fiil=tanda`, karena tandanya bisa berada di kata sebelumnya, misalnya قَدْ أَفْلَحَ di 3.2, untuk `susunan=idhafah` di 5.6, untuk `nashab=kasrah` di 5.8, untuk `susunan=naat` di 5.12, untuk `tempat=jar` di 5.13, untuk `susunan=ismiyyah`, `susunan=mubtada-khabar`, `susunan=khabar-dulu`, `susunan=fail`, `susunan=maful-bih`, `susunan=naibul-fail`, `susunan=khabar-kana`, `susunan=isim-inna`, `susunan=dua-maful`, dan `susunan=athaf` di Tahap 6, untuk `fiil=nashab` di 7.1, `fiil=jazm` di 7.3, dan `susunan=syarat` di 7.4, dan untuk `huruf=nafi`, karena arti مَا baru jelas bersama kata sesudahnya, misalnya مَا وَدَّعَكَ di 4.4.

Pilihan arti ditulis sebagai id kosakata. Gabungan kata ditulis `{ "teks": "dari Allah", "dari": ["min", "allah"] }`. Pengecoh khusus ditulis dengan `alasan`-nya sendiri.

## Latihan dan penutup

Jenis latihan di penutup sama dengan di pelajaran. Menambah penutup cukup dengan menambah `data/penutup/tahap-N.json`:

| Bidang | Isi |
| --- | --- |
| `format`, `tahap` | Nomor tahapnya sama dengan nama berkasnya |
| `judul` | Ayat yang diujikan, misalnya “al-Fatihah ayat 1–3”. Tampil di jalur belajar sesudah “Penutup: ” |
| `latihan` | Semua materi sampai akhir tahapnya boleh ditanyakan |
| `hasil` | `isi`, satu kalimat di layar hasil, dan `ayat` yang utuh |

`hasil.ayat` berisi `lokasi`, `kata`, `arti` tanpa nomor catatan kaki, dan `tandai`, yaitu nomor kata yang tampil kuning, mulai dari 0. Yang ditandai harus tepat kata yang ditanyakan di `latihan`, termasuk yang tulisannya sama di ayat lain. Kalau keliru, pemeriksa menyebut nomor yang benar.

| `jenis` | Isi |
| --- | --- |
| `ketuk-tanda` | `syarat`, tiga petunjuk (`petunjuk`, `bukan`, `terlewat`), dan soal berisi `kata` yang sudah dipotong. `jawab` memasangkan nomor bagian dengan syaratnya, atau `{}` kalau tidak ada |
| `buru` | `syarat`, dan soal berisi `ayat`, `petunjuk`, `umpan` untuk setiap kata, dan `jawab` berupa lokasi. `arti` boleh diisi `{ "ayat": "1:6", "teks": … }`, sama dengan terjemahannya tanpa nomor catatan kaki |
| `pilah` | Soal berisi `kata`, `jawab` (`isim`, `fiil`, atau `huruf`), dan `alasan`. Kata yang memuat huruf atau kata ganti yang menempel dipotong dengan `bagian`, lalu `tandai` menunjuk satu bagian yang menyala. Baru bisa dipakai mulai 4.1 |
| `pasang-arti` | Urutan 5 id kosakata di kolom `arti` dan `kata`, serta `ingat` untuk kelimanya |
| `arti-ayat` | `benar`, `ayat`, dan soal berisi `nyala` (lokasi kata yang menyala) dan 4 pilihan arti. Kunci berupa gabungan kata perlu `kutipan` dari arti ayatnya. Kalau satu ayat ditulis dalam beberapa potongan, kata yang menyala harus ada di potongan pertamanya |
| `pilih-arab` | Hanya di [bank soal](../bank/README.md). `benar`, `salah`, dan soal berisi `arti` serta 4 id kosakata di `pilihan` |
| `cari-arti` | Hanya di [bank soal](../bank/README.md). `benar`, `salah`, `belum`, dan soal berisi satu `ayat`, `cari` (lokasi kata yang dicari), `kosakata`, `arti`, `terjemahan`, dan `kenal`. `judul` boleh memuat `{arti}` |
| `tashrif` | `petunjuk`, dan soal berisi `akar`, `syarat` pelakunya, 4 `pilihan` kata dari ayat, `jawab`, dan `alasan` yang boleh memuat `{awalan}`, `{akhiran}`, dan `{pelaku}`. Pelakunya ditulis aplikasi di belakang `judul` |
| `akar` | `petunjuk`, `penjelasan` dengan isian `{akar}` dan `{seakar}`, dan soal berisi `kata`, `huruf` (ubinnya, mulai dari kanan), `akar`, dan `seakar` (banyaknya kata seakar). Kalau ketiganya tidak cocok, pemeriksa menyebut nilai yang benar, jadi tinggal disalin |
| `kenapa` | `judul` yang memuat `{harakat}`, dan soal berisi `kata` dengan `bagian` dan satu `tandai` di harakat akhir isimnya, `ayat` (paling banyak 70 huruf, boleh sebagian), 3 `pilihan` berupa syarat `kedudukan=`, `jawab`, `petunjuk`, dan `alasan`. Dua yang terakhir boleh memuat `{kata}` |
| `kembar` | `judul` yang memuat `{syarat}`, `syarat` (`bina=majhul` atau `bina=malum`), dan soal berisi 2 `pilihan` kata dari ayat yang hanya berbeda di syarat itu, `jawab`, `petunjuk`, dan `alasan`. Dua yang terakhir boleh memuat `{kata}` untuk jawabannya dan `{lain}` untuk pasangannya |
| `bedah` | 3 `pilihan` berisi `syarat` (`kedudukan=`) dan `teks`-nya di layar, dan soal berisi satu `ayat`, `arti` seperti di `buru`, `kata`, `lain`, dan `rujukan`. Setiap `kata` berisi `lokasi`, `jawab`, `irab`, `tanda`, tiga bantuan (`jenis`, `amil`, dan `mirip`, yaitu contoh sekedudukan dari ayat lain), `keliru` untuk kedua pilihan lain, dan `alasan`. Kata yang tidak ditanyakan disebut namanya di `lain`. `rujukan` menyebut kitab i'rab yang dipakai mencocokkan jawabannya, dengan tautannya, dan tidak tampil di layar |

Soal tambahan untuk latihan setelah pelajaran selesai ada di [bank soal](../bank/README.md), dengan bentuk yang sama.

Ulangan harian memakai soal dari pelajaran dan kosakata. “Tandai” menyimpan id pelajaran dan id soal. Keduanya tidak punya berkas sendiri.

### Menambah yang baru

- **Syarat:** tambahkan di `syarat.json`, misalnya `"jins=pr"`. Nilainya mengikuti kolom `bentuk` di [`data/olahan`](../olahan/README.md). `berarti` dipakai kalau semua kata yang memenuhinya harus berjenis itu, dan menentukan warnanya di latihan `buru`. Syarat `jenis=` juga punya `padanan`, misalnya “kata benda”, untuk latihan `pilah`. `bentuk` menggabungkan beberapa nilai untuk pelaku fi'il, misalnya `mudhari=kami`. `sebutan` boleh diisi kalau namanya berbeda di tengah kalimat, misalnya “ال” untuk “Tanda ال”. Syarat `isim=` dipakai di Tahap 2: `isim=muannats`, `isim=mutsanna`, dan `isim=jamak` menggabungkan kolom `bentuk`, sedangkan `isim=dhamir`, `isim=milik`, dan `isim=isyarah` dihitung dari potongan katanya di `alat/pelajaran/rujukan.mjs`. Syarat `fiil=tanda` di 3.2 juga dihitung di sana: سَـ, ta' sukun di akhir, atau قَدْ dan سَوْفَ di kata sebelumnya. Syarat `fiil=objek` di 3.9 juga: kata ganti di belakang fi'il yang bukan pelakunya, misalnya خَلَقَكُمْ, tetapi bukan خَلَقْنَا. Kata yang kata gantinya tidak ditulis lengkap, misalnya يَهْدِينِ, tidak dipakai. Syarat `huruf=jar`, `huruf=athaf`, `huruf=istifham`, dan `huruf=nafi` di Tahap 4 melihat kelas setiap potongan katanya. Syarat ini memakai `menempel: true`, karena hurufnya sering menempel di isim atau fi'il, misalnya بِٱلْقَلَمِ. Kata yang golongan hurufnya diragukan di sumber tidak dipakai, misalnya فَصَلِّ di 108:2:1 dan wawu untuk sumpah. Di `ketuk-tanda`, `huruf=jar` harus dipotong tepat di batas hurufnya. Syarat `tempel=depan` dan `tempel=belakang` di 4.5 mencari huruf dan kata ganti yang menempel. Semua tempelan di satu sisi menjadi satu `bagian`, misalnya فَسَ di فَسَيَكْفِيكَهُمُ. Syarat `belah=tiga` menghitung kata di dalam satu tulisan, dan `dhamir=huruf` di 4.6 mencari huruf yang ditempeli kata ganti, misalnya لَكَ. Keempatnya tidak memakai kata yang pelakunya menempel, misalnya خَلَقْنَا, dan `belah=tiga` juga tidak memakai kata ber-ال. Syarat `isim=maushul` di 4.7 dan `isim=istifham` di 4.8 mengikuti arti مَا dan مَن di ayatnya. Sumber kadang mencatat kata tanya sebagai maushul, misalnya مَا di 82:6:3, jadi kata seperti itu tetap dibaca satu per satu. Syarat `akar=` di 4.9 dan 4.10 membandingkan akar katanya. Akar yang dicari ditulis di `akar`, misalnya `"akar": "ع ب د"`, kecuali `akar=illat` yang mencari akar yang memuat wawu atau ya'. Kata yang akarnya tidak disebut sumber, atau berisi dua kata inti, tidak dipakai. Huruf akar di kalimat dipisah spasi tetap (U+00A0), supaya tidak terpotong ke baris berikutnya. Syarat `kedudukan=` untuk latihan `kenapa` mencocokkan isimnya dengan `data/olahan/irab-isim.tsv`, dan nilainya ditulis di `kedudukan`. `sebutan` tampil sesudah “Karena”, dan `kaidah` berisi kutipan kitabnya tanpa harakat beserta rujukannya. Syarat `akhir=kasrah` di 5.1 melihat harakat akhir isim yang lolos saringan i'rab, dan tidak memakai isim yang diikuti kata ganti, misalnya رَبِّكَ. Syarat `isim=mabni` di 5.2 mencari kata ganti, kata tunjuk, “yang”, dan kata tanya, kecuali bentuk untuk dua dan أَىّ. Syarat `irab=rafa`, `irab=nashab`, `irab=jar`, dan `irab=jazm` di 5.3 hanya memakai isim dan mudhari' yang lolos saringan dan bertanda dhammah, fathah, kasrah, atau sukun. Syarat `akhir=fathah` di 5.4 sama dengan `akhir=kasrah`, untuk fathah. Syarat `isim=majrur` di 5.5 mencari isim yang jar karena huruf jar, dan tidak memakai isim yang jar karena sebab lain, misalnya mudhaf ilaih dan sifat. Syarat `susunan=idhafah` di 5.6 selalu berisi dua kata: mudhaf dan mudhaf ilaihnya. Mulai 5.7, `irab=` juga mengenali tanda yang berupa huruf dan jamak muannats salim yang nashab, kalau hurufnya cocok dengan label sumber. Syarat `tanda=huruf` di 5.7 mencari mutsanna, jamak mudzakkar salim, dan asma' khamsah. Syarat `isim=muannats-salim` di 5.8 tidak memakai jamak yang ت-nya huruf akar, misalnya أَصْوَٰت. Syarat `nashab=kasrah` di 5.8 selalu berisi dua kata, karena nashab dan jarnya baru terlihat dari kata sebelumnya, misalnya وَعَمِلُوا۟ ٱلصَّـٰلِحَـٰتِ. Syarat `isim=khamsah` di 5.9 mencari أَب, أَخ, dan ذُو yang digabung dengan kata lain selain “-ku”. Syarat `isim=ghairu-munsharif` di 5.10 mencari isim tanpa tanwin yang jar dengan fathah di ayatnya, dan nama yang terbukti begitu di ayat lain, misalnya فِرْعَوْنُ. Isim lain yang polanya mirip, yang ber-ال, dan yang mudhaf tidak dipakai. Syarat `tanda=taqdiri` di 5.11 mencari isim yang berakhir alif, yang digabung dengan “-ku”, atau yang berakhir ya' asli selain saat nashab, serta mudhari' yang lolos saringan dengan tanda `taqdir`. `isim=taqdiri` sama, tetapi hanya untuk isim, supaya bisa dipakai di latihan `buru`. Yang dipanggil dengan يَا tidak dipakai. Syarat `susunan=naat` di 5.12 selalu berisi dua kata: man'ut, lalu sifat yang berlabel Adj di `irab-isim-disisihkan.tsv` dengan i'rab dan ال yang sama. `isim=naat` mencari sifatnya saja, untuk latihan `buru`. Sifat yang dipisahkan kata lain dari man'utnya tidak dipakai. Syarat `tempat=jar` di 5.13 mencari kata ganti yang menempel di huruf jar atau di isim sebagai pemiliknya. Kata mabni yang berdiri sendiri ditulis bersama kata sebelumnya, misalnya صِرَٰطَ ٱلَّذِينَ. Syarat `susunan=ismiyyah` di 6.1, `susunan=mubtada-khabar` di 6.2, dan `susunan=khabar-dulu` di 6.3 melihat dua kata, dari mubtada dan khabar yang lolos saringan. Frasa yang belum menjadi kalimat, misalnya idhafah dan na'at, tidak dipakai di soal ismiyyah. Syarat `isim=mubtada` di 6.3 tidak memakai kata ganti. Syarat `susunan=fail` di 6.4 dan `susunan=maful-bih` di 6.6 melihat fi'il dan isim tepat sesudahnya, dari isim yang lolos saringan. Fi'il yang ditempeli kata ganti tidak dipakai sebagai pengecoh, karena fa'il atau maf'ul bihnya bisa di sana. `susunan=maful-bih` juga mengenali إِيَّاكَ di depan fi'ilnya dan jamak muannats salim yang nashab. `isim=fail` dan `isim=maful-bih` mencari isimnya saja, untuk latihan `buru`. Syarat `fiil=mutaaddi` di 6.5 memakai fi'il yang objeknya disebut di ayat itu. Yang lazim adalah wazan ٱنفَعَلَ dan lema yang dipilih satu per satu di `lazim`, menurut ciri di Syadza al-'Arf halaman 37. Fi'il lain tidak dipakai, misalnya جَآءَ, yang kadang punya objek. Syarat `susunan=naibul-fail` di 6.8 dan `susunan=khabar-kana` di 6.9 juga melihat dua kata seperti `susunan=fail`. Na'ibul fa'il dipakai hanya kalau fi'ilnya lolos `bina=majhul`. Saudara كَانَ, misalnya لَيْسَ, ikut dihitung. Huruf مَا yang bekerja seperti لَيْسَ tidak dipakai, karena khabarnya tidak lolos saringan. `isim=khabar-kana` mencari khabarnya saja, untuk latihan `buru`. Syarat `susunan=isim-inna` di 6.10 melihat إِنَّ atau saudaranya dan isim tepat sesudahnya. إِنَّمَا dan إِنْ yang berarti jika menjadi pengecoh yang sah. Syarat `susunan=dua-maful` di 6.11 melihat dua isim nashab bersebelahan yang sama-sama berlabel Obj, dan fi'il sebelumnya harus ada di `ganda`, yaitu fi'il yang masuk ke mubtada dan khabar menurut al-Ajurrumiyyah. أَعْطَىٰ tidak termasuk. Syarat `susunan=athaf` di 6.12 melihat ma'thuf dan kata tepat di depannya, yang i'rabnya harus sama. Kalau i'rabnya berbeda, misalnya ٱللَّهِ وَٱلْفَتْحُ, yang diikuti kata lain, jadi bisa menjadi pengecoh. I'rab yang sama belum pasti berarti kata itu yang diikuti, misalnya di 74:31:32, jadi kunci `susunan=athaf` tetap dibaca satu per satu. `isim=isim-inna`, `isim=maful-kedua`, dan `isim=mathuf` mencari isimnya saja, untuk latihan `buru`. Syarat `fiil=nashab` di 7.1 dan `fiil=jazm` di 7.3 memakai mudhari' yang lolos saringan `alat/irab-fiil`. Kalau pilihannya dua kata, kata yang membuatnya nashab atau jazm harus ikut, misalnya لَن نُّؤْمِنَ. Amr tidak dipakai di soal jazm, karena al-Ajurrumiyyah menyebutnya selalu jazm. Syarat `fiil=khamsah` di 7.2 mencari mudhari' dengan alif, wawu, atau ya' untuk pelakunya, dengan atau tanpa nun. Syarat `susunan=syarat` di 7.4 melihat kata syarat dan mudhari' jazm tepat sesudahnya, misalnya فَمَن يَعْمَلْ. إِذَا dan لَوْ menjadi pengecoh yang sah, sedangkan kata syarat yang diikuti madhi tidak dipakai. `fiil=syarat` mencari fi'il syarat dan jawab pertamanya untuk latihan `buru`. Ma'thuf ke jawab, misalnya وَيُثَبِّتْ di 47:7:8, tidak dipakai. Kunci `fiil=syarat` tetap dibaca satu per satu, karena sumber tidak menyebut mana yang jawab. Syarat `fiil=taukid` di 7.5 mengikuti label nun penguat di sumber. Mudhari' yang bernun tasydid tetapi tidak berlabel, misalnya لَـَٔاتِيَنَّهُم di 7:17:2, tidak dipakai. Syarat `fiil=mazid` di 8.3 dan `fiil=wazan2` sampai `fiil=wazan10` di 8.4–8.9 membaca nomor wazan di kolom `bentuk`. Sumber kadang lupa menulis nomornya, misalnya فَتَعَاطَىٰ di 54:29:3, jadi kata tanpa nomor baru dianggap mujarrad kalau lemanya tiga huruf. Nama wazan, misalnya أَفْعَلَ, ditulis di `wazan` di `bentuk.json` beserta rujukannya, dan boleh dipakai di semua kalimat. Syarat `fiil=mitsal`, `fiil=ajwaf`, `fiil=naqish`, `fiil=lafif`, `fiil=mahmuz`, dan `fiil=mudhaaf` di Tahap 9 membaca huruf akarnya. Satu fi'il bisa dua golongan, misalnya جَآءَ yang ajwaf sekaligus mahmuz. Lafif tidak dipakai di soal mitsal, ajwaf, dan naqish, karena kitab berbeda-beda menyebutnya. Akar empat huruf dan لَيْسَ juga tidak dipakai. Syarat `isim=maful-muthlaq`, `isim=zharaf`, `isim=hal`, `isim=tamyiz`, `isim=maful-liajlih`, `isim=mustatsna`, `isim=isim-la`, `isim=munada`, `isim=taukid`, dan `isim=badal` di Tahap 10 mengikuti label kedudukan di sumber. Kata yang labelnya tidak ada atau i'rabnya tidak cocok tidak dipakai. Pilihannya boleh dua kata supaya jelas siapa yang dijelaskan, misalnya ٱلْإِنسَـٰنُ ضَعِيفًا, dan memenuhi syarat kalau salah satunya memenuhi. Label sumber kadang keliru, misalnya مَكَانًا di 19:57:2 yang berlabel tamyiz, jadi kuncinya tetap dibaca satu per satu. Syarat `isim=adad` di 10.11 mencari bilangan pokok. أَحَد, urutan, dan pecahan tidak dipakai. Syarat `huruf=sumpah`, `isim=sumpah`, dan `isim=penguat` di 10.12 melihat wawu sumpah dan lam penguat yang menempel. Syarat `fiil=hampir` dan `fiil=pujian` di 10.13 mengikuti lemanya. Syarat `isim=mudhaf-ilaih` di 11.1 mencari mudhaf ilaih yang lolos saringan i'rab, untuk latihan `buru`. Kata mabni, isim yang ditempeli kata ganti, dan isim sesudah مَعَ tidak dipakai. Syarat `bina=majhul` dan `bina=malum` di 6.7 memakai label sumber hanya kalau cocok dengan harakatnya, karena sebagian labelnya keliru: مِتُّمْ ditandai majhul, sedangkan يُعْرَضُ tidak. Kata seperti itu tidak dipakai, begitu juga ma'lum yang tulisannya mirip majhul, misalnya يُلْقُونَ. Jenis kata (`jins`) di sumber kadang mengikuti pemakaian di satu ayat, misalnya قَلْبٌ di 50:37:8 tercatat perempuan, jadi kunci muannats tetap dibaca satu per satu.
- **Istilah:** tambahkan di `istilah.json`. Tanpa `arti` dan `contoh`, istilahnya hanya dipakai untuk mencegahnya muncul terlalu awal. `umum` untuk kata yang juga punya arti sehari-hari, misalnya “huruf”. Kata seperti ini tidak wajib ditautkan. `dikenalkan` untuk istilah yang di pelajarannya baru dikenalkan sekilas, misalnya “tanwin” di 1.2. Contoh tanpa `label` tampil katanya saja.
- **Jenis latihan:** daftarkan di `LATIHAN` di `alat/pelajaran/soal.mjs`, bersama layarnya di aplikasi. Kalau jenisnya bertanya tentang kata di ayat, daftarkan juga di `DITANYA`. Lihat [kerangka latihan](../../docs/kerangka-latihan.md).

## Batas panjang

Dihitung untuk layar 390 × 844 tanpa menghitung harakat, dan diuji lagi di ponsel kecil pada task R2. Angkanya ada di `BATAS` di `alat/pelajaran/konteks.mjs`. Batas dari pola layar B2 hanya perkiraan, dan batas `judul` serta `tanya` ditaksir dari judul terpanjang di desain.
